import { deletedRow, liveRow, writeMoment, writeThrough } from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import type { RowWriter } from '../../db/row-writer.js';
import {
  AFTER_LIFTING_RANGE,
  CARDIO_PREFS_KEY,
  DEFAULT_GOAL,
  plansCardio,
  prefsOf,
  STANDALONE_RANGE,
  storedPrefs,
  TRAINING_GOALS,
  withSkipped,
  type CardioPrefs,
  type CardioShape,
  type TrainingGoal,
} from '../../engine/cardio/prefs.js';
import { formatZones, parseZones } from '../../engine/cardio/zones.js';
import { ROW_DATA } from '../../model/rows.js';
import type { CardioRepository } from './cardio.repository.js';
import type { SettingsChange, SettingsView } from './cardio.schemas.js';

/** The app's keys (`AppPrefs`, `TrainingProfile.settingsKey`). */
const KEYS = {
  prefs: CARDIO_PREFS_KEY,
  profile: 'trainingProfile',
  zones: 'heartZones',
  maxHeartRate: 'maxHeartRate',
  birthYear: 'birthYear',
} as const;

/** The stored cardio settings with what they were read from. */
export interface StoredCardio {
  prefs: CardioPrefs;
  goal: TrainingGoal;
  values: ReadonlyMap<string, unknown>;
}

function goalOf(profile: unknown): TrainingGoal {
  const goal =
    typeof profile === 'object' && profile !== null ? (profile as { goal?: unknown }).goal : null;
  return TRAINING_GOALS.find((known) => known === goal) ?? DEFAULT_GOAL;
}

async function read(repository: CardioRepository, trx: UserTransaction) {
  const rows = await repository.settings(trx, Object.values(KEYS));
  const values = new Map(rows.map((row) => [row.id, row.data.value as unknown]));
  const goal = goalOf(values.get(KEYS.profile));
  return { rows, stored: { goal, values, prefs: prefsOf(values.get(KEYS.prefs), goal) } };
}

export async function readCardioSettings(
  repository: CardioRepository,
  trx: UserTransaction,
): Promise<StoredCardio> {
  return (await read(repository, trx)).stored;
}

const wholeOrNull = (value: unknown): number | null =>
  typeof value === 'number' ? Math.round(value) : null;

function viewOf({ prefs, goal, values }: StoredCardio): SettingsView {
  return {
    goal,
    focus: prefs.focus,
    weekly_minutes: prefs.weeklyMinutes,
    after_lifting: prefs.afterLifting,
    standalone: prefs.standalone,
    skipped: prefs.skipped,
    plans_cardio: plansCardio(prefs),
    heart_zones: parseZones(values.get(KEYS.zones)),
    max_heart_rate: wholeOrNull(values.get(KEYS.maxHeartRate)),
    birth_year: wholeOrNull(values.get(KEYS.birthYear)),
    is_default: !values.has(KEYS.prefs),
  };
}

type ShapeChange = SettingsChange['standalone'];

function shapeWith(
  shape: CardioShape,
  change: ShapeChange,
  range: { min: number; max: number },
): CardioShape {
  const minutes = change?.minutes ?? shape.minutes;
  return {
    on: change?.on ?? shape.on,
    minutes: Math.min(range.max, Math.max(range.min, minutes)),
    activity: change?.activity === undefined ? shape.activity : change.activity,
  };
}

/** The settings with a change; a length outside its range is kept at the range's end. */
export function prefsWith(prefs: CardioPrefs, change: SettingsChange): CardioPrefs {
  const next: CardioPrefs = {
    ...prefs,
    focus: change.focus ?? prefs.focus,
    weeklyMinutes: change.weekly_minutes ?? prefs.weeklyMinutes,
    afterLifting: shapeWith(prefs.afterLifting, change.after_lifting, AFTER_LIFTING_RANGE),
    standalone: shapeWith(prefs.standalone, change.standalone, STANDALONE_RANGE),
  };
  return change.skipped === undefined ? next : withSkipped(next, change.skipped);
}

const PREFS_FIELDS = ['focus', 'weekly_minutes', 'after_lifting', 'standalone', 'skipped'] as const;

/** The settings rows a change writes: null forgets the key. */
function valuesOf({ prefs }: StoredCardio, change: SettingsChange): Map<string, unknown> {
  const { heart_zones: zones, max_heart_rate: max, birth_year: year } = change;
  const values = new Map<string, unknown>();
  if (PREFS_FIELDS.some((field) => change[field] !== undefined))
    values.set(KEYS.prefs, storedPrefs(prefsWith(prefs, change)));
  if (zones !== undefined) values.set(KEYS.zones, zones === null ? null : formatZones(zones));
  if (max !== undefined) values.set(KEYS.maxHeartRate, max);
  if (year !== undefined) values.set(KEYS.birthYear, year);
  return values;
}

export interface CardioSettingsService {
  get(userId: string): Promise<SettingsView>;
  /** Changes the fields sent; the stored settings keep the app's shape. */
  change(userId: string, change: SettingsChange): Promise<SettingsView>;
}

export function createCardioSettingsService(deps: {
  scope: UserScope;
  writer: RowWriter;
  repository: CardioRepository;
  now: () => Date;
}): CardioSettingsService {
  const { scope, repository, writer, now } = deps;
  return {
    get: (userId) =>
      scope(userId, async (trx) => viewOf(await readCardioSettings(repository, trx))),
    change: (userId, change) =>
      scope(userId, async (trx) => {
        const { rows, stored } = await read(repository, trx);
        const values = valuesOf(stored, change);
        const at = writeMoment(
          now,
          ...rows.filter((row) => values.has(row.id)).map((row) => row.updatedAt),
        );
        const writes = [...values].map(([key, value]) =>
          value === null
            ? deletedRow('settings', key, at)
            : liveRow('settings', key, at, ROW_DATA.settings.parse({ value })),
        );
        if (writes.length > 0) await writeThrough(writer, trx, userId, writes);
        return viewOf(await readCardioSettings(repository, trx));
      }),
  };
}
