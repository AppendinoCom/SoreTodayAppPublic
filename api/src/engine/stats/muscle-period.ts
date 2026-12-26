import { type LifterCalendar } from '../calendar/lifter-calendar.js';
import { dayOfWorkout, groupBy, sumBy, type InfoOf, type LogWorkout } from './log.js';
import { exerciseShares, FIGURE_MUSCLES, REGIONS, regionOf, type Region } from './muscles.js';
import { daysBetween, inBuckets, isWithin, type DaySpan, type StatsPeriod } from './period.js';
import { setCredit } from './sets.js';

/**
 * Muscles over time, counted as the app counts its muscle volume (`muscle_volume.dart`): each set
 * its credit, each muscle its share of the exercise.
 */

/** From this many credited sets in a day the day trained the muscle, not only touched it. */
export const TRAINED_FROM_SETS = 1;

/** The credited sets one exercise of a workout gave one muscle. */
export interface MuscleWorkEntry {
  muscle: string;
  exerciseId: string;
  workoutId: string;
  startedAt: string;
  day: string;
  sets: number;
}

export interface MuscleSpan {
  /** Credited sets in the span. */
  sets: number;
  setsPerWeek: number;
  /** The share of all credited sets, 0 to 1. */
  share: number;
  /** Days with at least one credited set, a week. */
  daysPerWeek: number;
}

export interface MuscleOverTime {
  muscle: string;
  region: Region;
  now: MuscleSpan;
  before: MuscleSpan | null;
  /** Credited sets per bucket of the period. */
  series: number[];
  /** The last day it was trained, ever; null when never. */
  lastTrainedOn: string | null;
  daysSince: number | null;
}

/** Everything the log gave every muscle, oldest first. */
export function muscleWork(
  workouts: readonly LogWorkout[],
  infoOf: InfoOf,
  calendar: LifterCalendar,
): MuscleWorkEntry[] {
  return workouts.flatMap((workout) => {
    const day = dayOfWorkout(workout, calendar);
    return workout.exercises.flatMap(({ exerciseId, sets }) => {
      const credit = sumBy(sets, setCredit);
      const info = infoOf(exerciseId);
      if (credit === 0 || info === undefined) return [];
      return [...exerciseShares(info.primaryMuscles, info.secondaryMuscles)].map(
        ([muscle, share]) => ({
          muscle,
          exerciseId,
          workoutId: workout.id,
          startedAt: workout.startedAt,
          day,
          sets: credit * share,
        }),
      );
    });
  });
}

/** The days the entries trained the muscle, oldest first. */
function trainedDays(entries: readonly MuscleWorkEntry[]): string[] {
  return [...groupBy(entries, (entry) => entry.day)]
    .filter(([, own]) => sumBy(own, (entry) => entry.sets) >= TRAINED_FROM_SETS)
    .map(([day]) => day)
    .sort();
}

function spanOf(entries: readonly MuscleWorkEntry[], all: number, weeks: number): MuscleSpan {
  const sets = sumBy(entries, (entry) => entry.sets);
  return {
    sets,
    setsPerWeek: sets / weeks,
    share: all === 0 ? 0 : sets / all,
    daysPerWeek: trainedDays(entries).length / weeks,
  };
}

/** Every muscle of the figure over the period, head to toe, also those that got nothing. */
export function musclesOverTime(
  work: readonly MuscleWorkEntry[],
  period: StatsPeriod,
  buckets: readonly DaySpan[],
  today = period.to,
): MuscleOverTime[] {
  const { before } = period;
  const within = (span: DaySpan) => work.filter((entry) => isWithin(entry.day, span));
  const now = within(period);
  const earlier = before === null ? null : within(before);
  const all = sumBy(now, (entry) => entry.sets);
  const allBefore = earlier === null ? 0 : sumBy(earlier, (entry) => entry.sets);
  return FIGURE_MUSCLES.map((muscle) => {
    const mine = (entries: readonly MuscleWorkEntry[]) =>
      entries.filter((entry) => entry.muscle === muscle);
    const own = mine(now);
    const lastTrainedOn = trainedDays(mine(work)).at(-1) ?? null;
    return {
      muscle,
      region: regionOf(muscle),
      now: spanOf(own, all, period.weeks),
      before: earlier === null ? null : spanOf(mine(earlier), allBefore, before?.weeks ?? 1),
      series: inBuckets(own, (entry) => entry.day, buckets).map((entries) =>
        sumBy(entries, (entry) => entry.sets),
      ),
      lastTrainedOn,
      daysSince: lastTrainedOn === null ? null : daysBetween(lastTrainedOn, today),
    };
  });
}

/** What part of all the sets a part of the body got. */
export interface RegionSplit {
  region: Region;
  sets: number;
  /** Of all sets, 0 to 1. */
  share: number;
  shareBefore: number | null;
}

/** How the sets were split between the parts of the body, now and before, head to toe. */
export function regionSplit(muscles: readonly MuscleOverTime[]): RegionSplit[] {
  return REGIONS.map((region) => {
    const own = muscles.filter((entry) => entry.region === region);
    const hasBefore = own.some((entry) => entry.before !== null);
    return {
      region,
      sets: sumBy(own, (entry) => entry.now.sets),
      share: sumBy(own, (entry) => entry.now.share),
      shareBefore: hasBefore ? sumBy(own, (entry) => entry.before?.share ?? 0) : null,
    };
  });
}

/** One exercise, or one workout, that fed a muscle in the period. */
export interface MuscleSource {
  id: string;
  sets: number;
  /** Credited sets per bucket of the period. */
  series: number[];
  /** Workouts it was done in. */
  workouts: number;
  lastAt: string;
}

/** What fed a muscle in a span (the app's sources sheet), most sets first. */
export function muscleSources(
  work: readonly MuscleWorkEntry[],
  muscle: string,
  span: DaySpan,
  buckets: readonly DaySpan[],
  by: 'exerciseId' | 'workoutId',
): MuscleSource[] {
  const own = work.filter((entry) => entry.muscle === muscle && isWithin(entry.day, span));
  return [...groupBy(own, (entry) => entry[by])]
    .map(([id, entries]) => ({
      id,
      sets: sumBy(entries, (entry) => entry.sets),
      series: inBuckets(entries, (entry) => entry.day, buckets).map((some) =>
        sumBy(some, (entry) => entry.sets),
      ),
      workouts: new Set(entries.map((entry) => entry.workoutId)).size,
      lastAt: entries.at(-1)?.startedAt ?? '',
    }))
    .sort((a, b) => b.sets - a.sets || (a.id < b.id ? -1 : 1));
}
