import {
  localDay,
  localWeekStart,
  UTC_CALENDAR,
  type LifterCalendar,
} from '../calendar/lifter-calendar.js';
import { exerciseShares, primaryReach } from './muscles.js';
import { isMuscleSet, isWorkSet, setCredit, type SetFacts } from './sets.js';

/** An exercise with the muscles it trains and its sets. */
export interface MuscleWork {
  primaryMuscles: readonly string[];
  secondaryMuscles: readonly string[];
  sets: readonly SetFacts[];
}

/** The same, done in a workout. */
export interface TrainedExercise extends MuscleWork {
  /** The workout's start, ISO. */
  startedAt: string;
}

export interface MuscleVolume {
  /** A muscle of the app's figure (a region's name is spread over its muscles). */
  muscle: string;
  /** Credited sets, the app's figure: set credit times the muscle's share of the exercise. */
  sets: number;
  /** Work sets of exercises that train the muscle as a primary one, each set once. */
  directSets: number;
  /** Work sets of exercises that train it only as a secondary one, each set once. */
  indirectSets: number;
}

export interface WeekVolume {
  /** The first day of the lifter's week, `2026-11-30`. */
  weekStart: string;
  /** Work sets of the week, each set once whatever it trains (the app's sets of a workout). */
  workSets: number;
  muscles: MuscleVolume[];
}

/** The first day of the lifter's week of an ISO moment (Monday in UTC by default). */
export function weekOf(moment: string, calendar: LifterCalendar = UTC_CALENDAR): string {
  return localWeekStart(localDay(moment, calendar), calendar);
}

/** `count` week starts, oldest first, the last of them `lastWeekStart`. */
export function weekStartsUpTo(lastWeekStart: string, count: number): string[] {
  return Array.from({ length: Math.max(0, count) }, (_, index) => {
    const date = new Date(`${lastWeekStart}T00:00:00Z`);
    date.setUTCDate(date.getUTCDate() - 7 * (count - 1 - index));
    return date.toISOString().slice(0, 10);
  });
}

interface WeekTally {
  workSets: number;
  muscles: Map<string, MuscleVolume>;
}

function addExercise(week: WeekTally, exercise: MuscleWork): void {
  week.workSets += exercise.sets.filter(isWorkSet).length;
  const credit = exercise.sets.reduce((sum, set) => sum + setCredit(set), 0);
  if (credit === 0) return;
  const count = exercise.sets.filter(isMuscleSet).length;
  const direct = primaryReach(exercise.primaryMuscles);
  for (const [muscle, share] of exerciseShares(
    exercise.primaryMuscles,
    exercise.secondaryMuscles,
  )) {
    const entry = week.muscles.get(muscle) ?? { muscle, sets: 0, directSets: 0, indirectSets: 0 };
    entry.sets += credit * share;
    if (direct.has(muscle)) entry.directSets += count;
    else entry.indirectSets += count;
    week.muscles.set(muscle, entry);
  }
}

const newTally = (): WeekTally => ({ workSets: 0, muscles: new Map() });

/** Muscles by most sets, then by name. */
const ranked = (week: WeekTally): MuscleVolume[] =>
  [...week.muscles.values()].sort(
    (a, b) => b.sets - a.sets || (a.muscle < b.muscle ? -1 : a.muscle > b.muscle ? 1 : 0),
  );

/** Sets per muscle of some exercises together, by the rule of `weeklyVolume`. */
export function volumeOf(exercises: readonly MuscleWork[]): {
  workSets: number;
  muscles: MuscleVolume[];
} {
  const tally = newTally();
  for (const exercise of exercises) addExercise(tally, exercise);
  return { workSets: tally.workSets, muscles: ranked(tally) };
}

/**
 * Sets per muscle and week of the lifter's calendar (default Monday to Sunday, UTC), counted as the app counts its muscle
 * volume (`app/lib/domain/stats/muscle_volume.dart`): each set its credit, each muscle its share
 * of the exercise. Weeks with work sets, and every week of `every` even without sets (so the
 * current week is there when it is still empty), oldest first; muscles by most sets, then by name.
 */
export function weeklyVolume(
  exercises: readonly TrainedExercise[],
  calendar: LifterCalendar = UTC_CALENDAR,
  every: readonly string[] = [],
): WeekVolume[] {
  const weeks = new Map<string, WeekTally>();
  for (const start of every) weeks.set(start, newTally());
  for (const exercise of exercises) {
    const start = weekOf(exercise.startedAt, calendar);
    const week = weeks.get(start) ?? newTally();
    weeks.set(start, week);
    addExercise(week, exercise);
  }
  return [...weeks.entries()]
    .filter(([start, week]) => week.workSets > 0 || every.includes(start))
    .sort(([a], [b]) => a.localeCompare(b))
    .map(([weekStart, week]) => ({
      weekStart,
      workSets: week.workSets,
      muscles: ranked(week),
    }));
}
