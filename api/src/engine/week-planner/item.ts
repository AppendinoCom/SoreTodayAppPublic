import {
  activityCardio,
  modalityOfActivity,
  plannedMinutes,
  type PlannedActivity,
} from '../cardio/planned.js';
import { knownModality, type ActivityType, type ModalityId } from '../cardio/modality.js';
import { isHardType, SESSION_TYPES, type SessionType } from '../cardio/template.js';
import { isRecord, type JsonRecord } from '../plan/program-day.js';

/**
 * One item of a planned week (the app's `PlannedSession`): lifting, cardio or a rest day. Its
 * document stays as it was stored; what the planner needs of it is read by the functions here, so
 * nothing a newer app wrote into it is lost.
 */

export type PlannedKind = 'strength' | 'cardio' | 'rest';

export interface PlanItem {
  id: string;
  /** `2026-12-23`. */
  day: string;
  kind: PlannedKind;
  sort_order: number;
  document: JsonRecord;
}

/** Why the planner put an item where it is; stored and sent by its name. */
export const PLAN_REASONS = [
  'programSchedule',
  'programNext',
  'routinePlan',
  'splitRotation',
  'easyWeek',
  'zone2Base',
  'zone2Support',
  'hardSession',
  'longSession',
  'afterLifting',
  'restAfterHard',
  'restBeforeHard',
  'restDay',
  'added',
  'yourPlan',
] as const;
export type PlanReason = (typeof PLAN_REASONS)[number];

export type Effort = 'easy' | 'moderate' | 'hard';
export type Importance = 'routine' | 'key' | 'race';

/** What the lifter planned themselves. */
export interface OwnActivity {
  type: ActivityType;
  /** The cardio it is done as; null for lifting, a hard day of anything and a rest day. */
  modality: ModalityId | null;
  distanceKm: number | null;
  effort: Effort;
  importance: Importance;
  isSkipped: boolean;
  isDone: boolean;
  /** Their answers to the proposals it raised, by the proposal's key. */
  answers: ReadonlyMap<string, string>;
}

export interface ItemCardio {
  type: SessionType;
  modality: ModalityId;
  zone: number | null;
  afterLifting: boolean;
}

export const FOCUSES = ['fullBody', 'upper', 'lower', 'push', 'pull', 'legs'] as const;
export type Focus = (typeof FOCUSES)[number];

const TYPES: readonly ActivityType[] = [
  'run',
  'ride',
  'swim',
  'hike',
  'sport',
  'strength',
  'hardDay',
  'rest',
];
const EFFORTS: readonly Effort[] = ['easy', 'moderate', 'hard'];
const IMPORTANCES: readonly Importance[] = ['routine', 'key', 'race'];
const ANSWERS = ['swapped', 'lighter', 'applied', 'declined'];

const oneOf = <T extends string>(known: readonly T[], value: unknown): T | null =>
  known.find((name) => name === value) ?? null;
const numberIn = (record: JsonRecord, key: string): number | null =>
  typeof record[key] === 'number' ? record[key] : null;

export const minutesOf = ({ document }: PlanItem): number | null => numberIn(document, 'minutes');

function answersOf(value: unknown): Map<string, string> {
  const entries = isRecord(value) ? Object.entries(value) : [];
  return new Map(
    entries.flatMap(([key, answer]) => {
      const known = oneOf(ANSWERS, answer);
      return known === null ? [] : [[key, known] as const];
    }),
  );
}

export function activityOf({ document }: PlanItem): OwnActivity | null {
  const { activity } = document;
  if (!isRecord(activity)) return null;
  const type = oneOf(TYPES, activity['type']);
  if (type === null) return null;
  return {
    type,
    modality: modalityOfActivity(activity as unknown as PlannedActivity),
    distanceKm: numberIn(activity, 'distanceKm'),
    effort: oneOf(EFFORTS, activity['effort']) ?? 'moderate',
    importance: oneOf(IMPORTANCES, activity['importance']) ?? 'routine',
    isSkipped: activity['skipped'] === true,
    isDone: activity['done'] === true,
    answers: answersOf(activity['proposals']),
  };
}

/** The cardio of an item: as stored, else what the lifter's activity starts as. */
export function cardioOf(item: PlanItem): ItemCardio | null {
  const { cardio, activity } = item.document;
  if (isRecord(cardio)) {
    const type = oneOf(SESSION_TYPES, cardio['type']);
    const modality = knownModality(cardio['modality'])?.id ?? null;
    if (type !== null && modality !== null)
      return {
        type,
        modality,
        zone: numberIn(cardio, 'zone'),
        afterLifting: cardio['afterLifting'] === true,
      };
  }
  if (activityOf(item) === null) return null;
  const started = activityCardio(activity as unknown as PlannedActivity, minutesOf(item));
  return started === null ? null : { ...started, zone: null, afterLifting: false };
}

const strengthIn = ({ document }: PlanItem): JsonRecord =>
  isRecord(document['strength']) ? document['strength'] : {};

export const focusOf = (item: PlanItem): Focus | null => oneOf(FOCUSES, strengthIn(item)['focus']);
/** Said by the plan; null when it says nothing of strength. */
export const legHeavyOf = (item: PlanItem): boolean | null =>
  isRecord(item.document['strength']) ? strengthIn(item)['legHeavy'] === true : null;
export const isLegHeavy = (item: PlanItem): boolean => legHeavyOf(item) ?? false;
/** An intro or deload week of the program. */
export const isEasyWeek = (item: PlanItem): boolean => {
  const kind = strengthIn(item)['easyWeek'];
  return kind === 'intro' || kind === 'deload';
};

export const isFixed = ({ document }: PlanItem): boolean => document['fixed'] === true;
export const isRest = ({ kind }: PlanItem): boolean => kind === 'rest';
export const isSkipped = (item: PlanItem): boolean => activityOf(item)?.isSkipped ?? false;
export const isAfterLifting = (item: PlanItem): boolean => cardioOf(item)?.afterLifting ?? false;
/** Minutes of the cardio after lifting that go with a day's lifting; null without any. */
export function blockMinutesOf(day: readonly PlanItem[]): number | null {
  if (!day.some(({ kind }) => kind === 'strength')) return null;
  const blocks = day.filter((item) => isAfterLifting(item) && !isSkipped(item));
  if (blocks.length === 0) return null;
  return blocks.reduce((sum, item) => sum + (minutesOf(item) ?? 0), 0);
}
/** It matters: a key activity or a race. */
export const isProtected = (item: PlanItem): boolean =>
  (activityOf(item)?.importance ?? 'routine') !== 'routine';

/** Takes real effort: hard cardio, or lifting outside an easy week. */
export function isHard(item: PlanItem): boolean {
  const activity = activityOf(item);
  if (activity !== null) return activity.effort === 'hard';
  if (item.kind === 'cardio') {
    const cardio = cardioOf(item);
    return cardio !== null && isHardType(cardio.type);
  }
  return item.kind === 'strength' && !isEasyWeek(item);
}

/** The heart-rate zone an effort stands for. */
export const ZONE_OF_EFFORT: Readonly<Record<Effort, number>> = { easy: 2, moderate: 3, hard: 4 };

/** About how long an item is: its minutes, else its distance at an easy pace; 0 when neither. */
export function plannedMinutesOf(item: PlanItem): number {
  const minutes = minutesOf(item);
  if (minutes !== null) return minutes;
  const km = activityOf(item)?.distanceKm ?? null;
  const cardio = cardioOf(item);
  if (km === null || cardio === null) return 0;
  return Math.round(plannedMinutes(cardio.modality, null, km));
}

/** Day first, then the order within the day. */
export const byDayAndOrder = (a: PlanItem, b: PlanItem): number =>
  a.day.localeCompare(b.day) || a.sort_order - b.sort_order;

/** The item with some fields of its document changed. */
export const withDocument = (item: PlanItem, change: JsonRecord): PlanItem => ({
  ...item,
  document: { ...item.document, ...change },
});
