import { knownModality, MODALITY_IDS, type ModalityId } from './modality.js';

/**
 * The lifter's cardio settings (the app's `CardioPrefs`), stored as one setting, {@link
 * CARDIO_PREFS_KEY}. The week has a target in minutes made of short blocks after lifting and of
 * sessions of their own. The goal is the training profile's and is not stored here.
 */
export const CARDIO_PREFS_KEY = 'cardio';

export const TRAINING_GOALS = ['loseFat', 'generalFitness', 'buildMuscle', 'getStronger'] as const;
export type TrainingGoal = (typeof TRAINING_GOALS)[number];

/** What a lifter trains for until they say (the app's `TrainingProfile`). */
export const DEFAULT_GOAL: TrainingGoal = 'buildMuscle';

export const RUN_FOCUSES = ['keepFit', 'beginner', 'fiveK', 'tenK'] as const;
export type RunFocus = (typeof RUN_FOCUSES)[number];

/** One kind of cardio of the week. Off, it keeps its length and activity. */
export interface CardioShape {
  on: boolean;
  minutes: number;
  /** What it is done on by preference; null is any. */
  activity: ModalityId | null;
}

export interface CardioPrefs {
  focus: RunFocus;
  /** 0 is no cardio planned. */
  weeklyMinutes: number;
  afterLifting: CardioShape;
  standalone: CardioShape;
  /** Activities the lifter does not do, in the catalogue's order. */
  skipped: ModalityId[];
}

export const AFTER_LIFTING_RANGE = { min: 5, max: 30, step: 5 } as const;
export const STANDALONE_RANGE = { min: 20, max: 120, step: 5 } as const;
export const WEEKLY_RANGE = { min: 0, max: 600, step: 10 } as const;

const clamp = (value: number, range: { min: number; max: number }): number =>
  Math.min(range.max, Math.max(range.min, Math.round(value)));

const shape = (on: boolean, minutes: number): CardioShape => ({ on, minutes, activity: null });

const DEFAULTS: Record<TrainingGoal, readonly [number, CardioShape, CardioShape]> = {
  loseFat: [90, shape(true, 15), shape(true, 30)],
  generalFitness: [60, shape(true, 10), shape(true, 30)],
  buildMuscle: [40, shape(false, 10), shape(true, 20)],
  getStronger: [20, shape(false, 10), shape(true, 20)],
};

/** What a goal gets when the lifter never set anything. */
export function defaultPrefs(goal: TrainingGoal): CardioPrefs {
  const [weeklyMinutes, afterLifting, standalone] = DEFAULTS[goal];
  return { focus: 'keepFit', weeklyMinutes, afterLifting, standalone, skipped: [] };
}

type Json = Record<string, unknown>;
const isRecord = (value: unknown): value is Json =>
  typeof value === 'object' && value !== null && !Array.isArray(value);
const numberOf = (value: unknown): number | null => (typeof value === 'number' ? value : null);
const modalityId = (value: unknown): ModalityId | null => knownModality(value)?.id ?? null;

function shapeOf(
  json: unknown,
  fallback: CardioShape,
  range: { min: number; max: number },
): CardioShape {
  if (!isRecord(json)) return fallback;
  return {
    on: typeof json['on'] === 'boolean' ? json['on'] : fallback.on,
    minutes: clamp(numberOf(json['minutes']) ?? fallback.minutes, range),
    activity: modalityId(json['activity']),
  };
}

/**
 * The stored settings; nothing stored is the goal's default. Settings from before the weekly
 * target (days a week × minutes a session) are read as that product.
 */
export function prefsOf(json: unknown, goal: TrainingGoal): CardioPrefs {
  const base = defaultPrefs(goal);
  if (!isRecord(json)) return base;
  const off = Array.isArray(json['skip']) ? json['skip'] : [];
  const skipped = MODALITY_IDS.filter((id) => off.includes(id));
  const focus = RUN_FOCUSES.find((known) => known === json['focus']) ?? 'keepFit';
  const weekly = numberOf(json['weeklyMinutes']);
  if (weekly === null) return { ...migrated(json, base), focus, skipped };
  return {
    focus,
    weeklyMinutes: clamp(weekly, WEEKLY_RANGE),
    afterLifting: shapeOf(json['afterLifting'], base.afterLifting, AFTER_LIFTING_RANGE),
    standalone: shapeOf(json['standalone'], base.standalone, STANDALONE_RANGE),
    skipped,
  };
}

function migrated(json: Json, base: CardioPrefs): CardioPrefs {
  const days = clamp(numberOf(json['days']) ?? 3, { min: 1, max: 7 });
  const minutes = clamp(numberOf(json['minutes']) ?? 30, { min: 10, max: 180 });
  const favourite = modalityId(json['favourite']);
  return {
    ...base,
    weeklyMinutes: clamp(days * minutes, WEEKLY_RANGE),
    afterLifting: { ...base.afterLifting, activity: favourite },
    standalone: { on: true, minutes: clamp(minutes, STANDALONE_RANGE), activity: favourite },
  };
}

/** Whether the app plans cardio at all: a target above 0 and at least one kind on. */
export const plansCardio = (prefs: CardioPrefs): boolean =>
  prefs.weeklyMinutes > 0 && (prefs.afterLifting.on || prefs.standalone.on);

export const favouriteOf = (prefs: CardioPrefs): ModalityId | null =>
  prefs.standalone.activity ?? prefs.afterLifting.activity;

/** The length of a usual session: one of its own when those are on, else a block after lifting. */
const usualMinutes = ({ standalone, afterLifting }: CardioPrefs): number =>
  standalone.on || !afterLifting.on ? standalone.minutes : afterLifting.minutes;

const storedShape = ({ on, minutes, activity }: CardioShape): Json => ({
  on,
  minutes,
  ...(activity === null ? {} : { activity }),
});

/**
 * The stored shape. `days`, `minutes` and `favourite` are what clients from before the weekly
 * target read.
 */
export function storedPrefs(prefs: CardioPrefs): Json {
  const minutes = usualMinutes(prefs);
  const favourite = favouriteOf(prefs);
  return {
    focus: prefs.focus,
    weeklyMinutes: prefs.weeklyMinutes,
    afterLifting: storedShape(prefs.afterLifting),
    standalone: storedShape(prefs.standalone),
    days: clamp(Math.ceil(prefs.weeklyMinutes / minutes), { min: 1, max: 7 }),
    minutes,
    ...(favourite === null ? {} : { favourite }),
    ...(prefs.skipped.length === 0 ? {} : { skip: prefs.skipped }),
  };
}

/** The settings with these activities not done; one of them is no preference of either kind. */
export function withSkipped(prefs: CardioPrefs, off: readonly ModalityId[]): CardioPrefs {
  const skipped = MODALITY_IDS.filter((id) => off.includes(id));
  const clear = (kind: CardioShape): CardioShape =>
    kind.activity !== null && skipped.includes(kind.activity) ? { ...kind, activity: null } : kind;
  return {
    ...prefs,
    skipped,
    afterLifting: clear(prefs.afterLifting),
    standalone: clear(prefs.standalone),
  };
}
