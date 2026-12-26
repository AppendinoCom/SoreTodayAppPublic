import { fulfils } from '../cardio/planned.js';
import { sumBy } from '../stats/log.js';
import { hasDoneBlock, hasDoneCardio, hasLifted, type DayActual } from './actuals.js';
import {
  activityOf,
  cardioOf,
  isAfterLifting,
  isRest,
  isSkipped,
  minutesOf,
  plannedMinutesOf,
  type PlanItem,
} from './item.js';

/** Where the week stands against its plan (the app's `week_progress.dart`). */

export const ITEM_STATUSES = ['done', 'missed', 'today', 'upcoming', 'skipped'] as const;
export type ItemStatus = (typeof ITEM_STATUSES)[number];

export interface StatusContext {
  today: string;
  actuals: readonly DayActual[];
  /** The workouts of the log. */
  workoutIds: ReadonlySet<string>;
}

/** Whether something of its kind was done on its day. */
function isMatched(item: PlanItem, actual: DayActual | undefined): boolean {
  if (item.kind === 'rest') return false;
  if (item.kind === 'strength') return hasLifted(actual);
  const activity = activityOf(item);
  if (activity !== null) return fulfils(activity.type, actual?.modalities ?? new Set());
  return hasDoneCardio(actual) || (isAfterLifting(item) && hasDoneBlock(actual));
}

export function statusOf(item: PlanItem, context: StatusContext): ItemStatus {
  const { today, actuals, workoutIds } = context;
  const { workoutId } = item.document;
  if (typeof workoutId === 'string' && workoutIds.has(workoutId)) return 'done';
  if (isSkipped(item)) return 'skipped';
  if (activityOf(item)?.isDone === true) return 'done';
  const actual = actuals.find(({ day }) => day === item.day);
  if (item.day <= today && isMatched(item, actual)) return 'done';
  if (item.day < today) return isRest(item) ? 'done' : 'missed';
  return item.day === today ? 'today' : 'upcoming';
}

/** The week in numbers: what the plan has against what was done. */
export interface WeekTotals {
  /** Lifting days; a block after lifting is part of its day. */
  strength_planned: number;
  strength_done: number;
  /** Cardio of its own; blocks after lifting count only in the minutes. */
  cardio_planned: number;
  cardio_done: number;
  /** Working sets of lifting done. */
  work_sets: number;
  cardio_minutes_planned: number;
  cardio_minutes_done: number;
  /** The week's cardio target; null when the lifter plans none. */
  cardio_minutes_target: number | null;
  /** Minutes of the planned cardio meant for zone 2. */
  zone2_minutes_planned: number;
  /** Minutes done in zones 1 to 5; null when no watch recorded them. */
  zone_minutes_done: number[] | null;
}

/** The days of lifting: those done and those the plan has, a day that has both counted once. */
export function liftingDays(
  plan: readonly PlanItem[],
  actuals: readonly DayActual[],
): { done: number; planned: number } {
  const done = actuals.filter(hasLifted).map(({ day }) => day);
  const planned = plan
    .filter((item) => item.kind === 'strength' && !isSkipped(item))
    .map(({ day }) => day);
  return { done: done.length, planned: new Set([...done, ...planned]).size };
}

/** Minutes of the planned cardio still to come. */
export const cardioAhead = (plan: readonly PlanItem[], context: StatusContext): number =>
  sumBy(
    plan.filter(
      (item) => item.kind === 'cardio' && ['today', 'upcoming'].includes(statusOf(item, context)),
    ),
    plannedMinutesOf,
  );

function zoneMinutes(actuals: readonly DayActual[]): number[] | null {
  const zones = actuals.flatMap(({ zoneSeconds }) => (zoneSeconds === null ? [] : [zoneSeconds]));
  if (zones.length === 0) return null;
  return [0, 1, 2, 3, 4].map((zone) =>
    Math.round(sumBy(zones, (seconds) => seconds[zone] ?? 0) / 60),
  );
}

export function weekTotals(
  plan: readonly PlanItem[],
  actuals: readonly DayActual[],
  cardioTarget: number | null,
): WeekTotals {
  const cardio = plan.filter(({ kind }) => kind === 'cardio');
  const minutes = (item: PlanItem) => minutesOf(item) ?? 0;
  return {
    strength_planned: plan.filter(({ kind }) => kind === 'strength').length,
    strength_done: actuals.filter(hasLifted).length,
    cardio_planned: cardio.filter((item) => !isAfterLifting(item)).length,
    cardio_done: sumBy(actuals, ({ cardioSessions }) => cardioSessions),
    work_sets: sumBy(actuals, ({ workSets }) => workSets),
    cardio_minutes_planned: sumBy(cardio, minutes),
    cardio_minutes_done: sumBy(actuals, ({ cardioMinutes }) => cardioMinutes),
    cardio_minutes_target: cardioTarget,
    zone2_minutes_planned: sumBy(
      cardio.filter((item) => cardioOf(item)?.zone === 2),
      minutes,
    ),
    zone_minutes_done: zoneMinutes(actuals),
  };
}
