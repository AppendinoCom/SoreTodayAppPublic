import { localDay, type LifterCalendar } from '../calendar/lifter-calendar.js';
import { cardioActivities, type CardioActivity } from '../cardio/log.js';
import { modalityOf, type ModalityId, type PaceStyle } from '../cardio/modality.js';
import {
  modalityStats,
  onTarget,
  totalsByModality,
  type CardioTotal,
  type ModalityStats,
  type ModalityTotal,
} from '../cardio/stats.js';
import { sumBy, type InfoOf, type LogWorkout } from './log.js';
import { inBuckets, isWithin, type DaySpan, type StatsPeriod } from './period.js';

/** Cardio of a period, by the rules of the cardio progress (`engine/cardio/stats.ts`). */

export interface CardioSum extends CardioTotal {
  /** Seconds in heart-rate zones 1 to 5, from the sessions a watch recorded. */
  zoneSeconds: number[];
}

/** What one activity adds up to, with its own time in zones. */
export interface ModalitySum extends ModalityTotal, CardioSum {}

export interface CardioBucket extends DaySpan, CardioSum {
  /** Most time first. */
  modalities: ModalitySum[];
}

export interface CardioModalityPeriod extends ModalityStats, CardioSum {
  name: string;
  paceStyle: PaceStyle;
  /** The same activity in the period before; null without one. */
  before: CardioTotal | null;
  /** Average heart rate of its sessions that have one, by their time. */
  heartRate: number | null;
  onTarget: number | null;
}

export interface CardioPeriod {
  now: CardioSum;
  before: CardioSum | null;
  series: CardioBucket[];
  onTarget: number | null;
  /** What was done in the period, most time first; bests are of the period too. */
  modalities: CardioModalityPeriod[];
}

const ZONES = [0, 1, 2, 3, 4];

const zonesOf = (activities: readonly CardioActivity[]): number[] =>
  ZONES.map((zone) => sumBy(activities, (a) => a.zoneSeconds?.[zone] ?? 0));

function sumOf(activities: readonly CardioActivity[]): CardioSum {
  return {
    seconds: sumBy(activities, (a) => a.seconds),
    meters: sumBy(activities, (a) => a.meters),
    sessions: activities.length,
    zoneSeconds: zonesOf(activities),
  };
}

const sumsByModality = (activities: readonly CardioActivity[]): ModalitySum[] =>
  totalsByModality(activities).map((total) => ({
    ...total,
    zoneSeconds: zonesOf(activities.filter((a) => a.modality === total.modality)),
  }));

function heartRateOf(activities: readonly CardioActivity[]): number | null {
  const measured = activities.filter((a) => a.heartRate !== null && a.seconds > 0);
  const time = sumBy(measured, (a) => a.seconds);
  return time === 0
    ? null
    : Math.round(sumBy(measured, (a) => (a.heartRate ?? 0) * a.seconds) / time);
}

export function cardioOfLog(workouts: readonly LogWorkout[], infoOf: InfoOf): CardioActivity[] {
  return cardioActivities(
    workouts.flatMap(({ id, startedAt, plan, exercises }) =>
      exercises.map(({ exerciseId, slotId, sets }) => ({
        workoutId: id,
        startedAt,
        exerciseId,
        slotId,
        plan,
        sets,
      })),
    ),
    infoOf,
  );
}

function modalityOfPeriod(
  stats: ModalityStats,
  own: readonly CardioActivity[],
  before: ReadonlyMap<ModalityId, CardioTotal> | null,
): CardioModalityPeriod {
  const { name, paceStyle } = modalityOf(stats.modality);
  const none = { seconds: 0, meters: 0, sessions: 0 };
  const mine = own.filter((activity) => activity.modality === stats.modality);
  return {
    ...stats,
    zoneSeconds: zonesOf(mine),
    name,
    paceStyle,
    before: before === null ? null : (before.get(stats.modality) ?? none),
    heartRate: heartRateOf(mine),
    onTarget: onTarget(mine),
  };
}

export function cardioPeriod(
  activities: readonly CardioActivity[],
  period: StatsPeriod,
  buckets: readonly DaySpan[],
  calendar: LifterCalendar,
): CardioPeriod {
  const dayOf = (activity: CardioActivity) => localDay(activity.at, calendar);
  const own = activities.filter((activity) => isWithin(dayOf(activity), period));
  const { before } = period;
  const earlier = before === null ? null : activities.filter((a) => isWithin(dayOf(a), before));
  const totalsBefore =
    earlier === null
      ? null
      : new Map(totalsByModality(earlier).map(({ modality, ...total }) => [modality, total]));
  return {
    now: sumOf(own),
    before: earlier === null ? null : sumOf(earlier),
    series: inBuckets(own, dayOf, buckets).map((some, i) => ({
      ...(buckets[i] as DaySpan),
      ...sumOf(some),
      modalities: sumsByModality(some),
    })),
    onTarget: onTarget(own),
    modalities: modalityStats(own).map((stats) => modalityOfPeriod(stats, own, totalsBefore)),
  };
}
