import { localDay, localWeekStart, type LifterCalendar } from '../calendar/lifter-calendar.js';
import type { CardioActivity } from './log.js';
import { isRunning, MODALITIES, modalityOf, sameFamily, type ModalityId } from './modality.js';

/** Cardio over time (the app's `cardio_stats.dart` and `cardio_zone_stats.dart`). */

export interface CardioTotal {
  seconds: number;
  meters: number;
  sessions: number;
}

export interface ModalityTotal extends CardioTotal {
  modality: ModalityId;
}

export interface CardioStatsWeek {
  weekStart: string;
  seconds: number;
  meters: number;
  /** Most time first. */
  modalities: ModalityTotal[];
  /** Seconds in heart-rate zones 1 to 5, from the sessions a watch recorded. */
  zoneSeconds: number[];
}

export interface PacePoint {
  at: string;
  workoutId: string;
  /** Seconds per kilometre. */
  pace: number;
}

export interface BestEffort {
  meters: number;
  seconds: number;
  at: string;
  workoutId: string;
}

export interface ModalityStats extends ModalityTotal {
  pace: PacePoint[];
  best: BestEffort[];
  longest: CardioActivity | null;
  farthest: CardioActivity | null;
}

export interface CardioProgress {
  weeks: CardioStatsWeek[];
  /** The share of the time with a heart rate spent in the planned zone, 0 to 1. */
  onTarget: number | null;
  /** Everything done on each activity, most time first. */
  modalities: ModalityStats[];
}

export const weekOfActivity = (activity: CardioActivity, calendar: LifterCalendar): string =>
  localWeekStart(localDay(activity.at, calendar), calendar);

/** Totals per activity, most time first; of two as long, in the catalogue's order. */
export function totalsByModality(activities: readonly CardioActivity[]): ModalityTotal[] {
  return MODALITIES.flatMap(({ id }) => {
    const own = activities.filter((activity) => activity.modality === id);
    if (own.length === 0) return [];
    return [
      {
        modality: id,
        seconds: own.reduce((sum, a) => sum + a.seconds, 0),
        meters: own.reduce((sum, a) => sum + a.meters, 0),
        sessions: own.length,
      },
    ];
  }).sort((a, b) => b.seconds - a.seconds);
}

/** Time, distance and zones of every week of `weekStarts`, empty ones included. */
export function cardioWeeks(
  activities: readonly CardioActivity[],
  calendar: LifterCalendar,
  weekStarts: readonly string[],
): CardioStatsWeek[] {
  return weekStarts.map((weekStart) => {
    const own = activities.filter((a) => weekOfActivity(a, calendar) === weekStart);
    const modalities = totalsByModality(own);
    return {
      weekStart,
      seconds: modalities.reduce((sum, total) => sum + total.seconds, 0),
      meters: modalities.reduce((sum, total) => sum + total.meters, 0),
      modalities,
      zoneSeconds: [0, 1, 2, 3, 4].map((zone) =>
        own.reduce((sum, a) => sum + (a.zoneSeconds?.[zone] ?? 0), 0),
      ),
    };
  });
}

/** How well sessions with a planned zone kept to it; null without any heart rate. */
export function onTarget(activities: readonly CardioActivity[]): number | null {
  let inZone = 0;
  let total = 0;
  for (const { zoneSeconds, targetZone } of activities) {
    if (zoneSeconds === null || targetZone === null) continue;
    inZone += zoneSeconds[targetZone - 1] ?? 0;
    total += zoneSeconds.reduce((sum, seconds) => sum + seconds, 0);
  }
  return total === 0 ? null : inZone / total;
}

/** The pace of every session of at least a kilometre (300 m of a swim), oldest first. */
export function paceTrend(
  activities: readonly CardioActivity[],
  modality: ModalityId,
): PacePoint[] {
  const least = modality === 'swim' ? 300 : 1000;
  return activities
    .filter((a) => sameFamily(a.modality, modality) && a.meters >= least)
    .filter((a) => a.seconds > 0)
    .map(({ at, workoutId, seconds, meters }) => ({
      at,
      workoutId,
      pace: seconds / (meters / 1000),
    }));
}

/** The distances best efforts are kept for. */
export function effortDistances(modality: ModalityId): readonly number[] {
  switch (modalityOf(modality).paceStyle) {
    case 'per500m':
      return [500, 2000, 5000];
    case 'per100m':
      return [400, 1000, 1500];
    case 'speed':
      return [5000, 10000, 20000];
    default:
      return isRunning(modality) ? [1000, 5000, 10000, 21097] : [1000, 5000];
  }
}

/**
 * The fastest time over each distance, from a session or a set that covered at least that far, at
 * its average pace; a distance never covered is left out.
 */
export function bestEfforts(
  activities: readonly CardioActivity[],
  modality: ModalityId,
): BestEffort[] {
  const efforts = activities
    .filter((a) => sameFamily(a.modality, modality))
    .flatMap((a) => a.efforts)
    .map((effort) => ({ ...effort, pace: effort.seconds / (effort.meters / 1000) }))
    .sort((a, b) => a.pace - b.pace);
  return effortDistances(modality).flatMap((meters) => {
    const best = efforts.find((effort) => effort.meters >= meters);
    if (best === undefined) return [];
    const { at, workoutId, pace } = best;
    return [{ meters, seconds: Math.round((pace * meters) / 1000), at, workoutId }];
  });
}

/** The activity with the most of `value`; of two alike the earlier one. */
function topOf(
  activities: readonly CardioActivity[],
  value: (activity: CardioActivity) => number,
): CardioActivity | null {
  return activities.reduce<CardioActivity | null>(
    (top, activity) => (top === null || value(activity) > value(top) ? activity : top),
    null,
  );
}

export function modalityStats(activities: readonly CardioActivity[]): ModalityStats[] {
  return totalsByModality(activities).map((total) => {
    const own = activities.filter((activity) => activity.modality === total.modality);
    return {
      ...total,
      pace: paceTrend(activities, total.modality),
      best: bestEfforts(activities, total.modality),
      longest: topOf(own, (a) => a.seconds),
      farthest: topOf(
        own.filter((a) => a.meters > 0),
        (a) => a.meters,
      ),
    };
  });
}

/** What the Cardio progress screen shows: `weekStarts` by week, the rest over the whole log. */
export function cardioProgress(
  activities: readonly CardioActivity[],
  calendar: LifterCalendar,
  weekStarts: readonly string[],
): CardioProgress {
  return {
    weeks: cardioWeeks(activities, calendar, weekStarts),
    onTarget: onTarget(activities),
    modalities: modalityStats(activities),
  };
}
