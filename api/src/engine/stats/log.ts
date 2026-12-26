import { localDay, type LifterCalendar } from '../calendar/lifter-calendar.js';
import type { CardioMetrics } from '../cardio/metrics.js';
import { programWeekKind, type WeekKind } from '../plan/week-kind.js';
import type { SetFacts } from './sets.js';

/** The training log as the statistics over time read it: every workout with its exercises. */

export interface LogSet extends SetFacts {
  /** Reps left in the tank, when the lifter logged it. */
  rir: number | null;
  cardio: CardioMetrics | null;
  loggedAt: string;
}

export interface LogExercise {
  exerciseId: string;
  slotId: string | null;
  sets: LogSet[];
}

/** Where in a program run a workout belongs. */
export interface ProgramPosition {
  programId: string;
  cycle: number;
  weekNumber: number;
  dayId: string;
}

export interface LogWorkout {
  id: string;
  startedAt: string;
  completedAt: string | null;
  pausedSeconds: number;
  pausedAt: string | null;
  name: string | null;
  position: ProgramPosition | null;
  /** The plan the workout carries, when it is one of its own. */
  plan: unknown;
  exercises: LogExercise[];
}

/** What the statistics need to know of an exercise. */
export interface ExerciseInfo {
  name: string;
  primaryMuscles: readonly string[];
  secondaryMuscles: readonly string[];
  libraryId: string | null;
  inputMode: string | null;
}

export type InfoOf = (exerciseId: string) => ExerciseInfo | undefined;

/**
 * Whether a workout is training (the app's `countsAsActivity`): finished, or with a set logged.
 * One begun and left without a set is not.
 */
export const countsAsActivity = (workout: LogWorkout): boolean =>
  workout.completedAt !== null || workout.exercises.some((exercise) => exercise.sets.length > 0);

/** The lifter's day a workout was started on. */
export const dayOfWorkout = (workout: LogWorkout, calendar: LifterCalendar): string =>
  localDay(workout.startedAt, calendar);

/** The program documents by id, for the kind of the week a workout was done in. */
export type Programs = ReadonlyMap<string, unknown>;

/**
 * The kind of program week a workout was done in (the app's `WeekKinds`): normal outside a
 * program, for a program no longer known and past its weeks.
 */
export function weekKindAt(position: ProgramPosition | null, programs: Programs): WeekKind {
  if (position === null) return 'normal';
  const program = programs.get(position.programId);
  return program === undefined ? 'normal' : programWeekKind(program, position.weekNumber);
}

/** Of two moments the earlier first; moments may be written in different ISO forms. */
export const byMoment = (a: string, b: string): number => Date.parse(a) - Date.parse(b);

export const sumBy = <T>(items: readonly T[], value: (item: T) => number): number =>
  items.reduce((sum, item) => sum + value(item), 0);

/** The items under each key, in their order. */
export function groupBy<T, K>(items: readonly T[], keyOf: (item: T) => K): Map<K, T[]> {
  const groups = new Map<K, T[]>();
  for (const item of items) {
    const key = keyOf(item);
    const group = groups.get(key);
    if (group === undefined) groups.set(key, [item]);
    else group.push(item);
  }
  return groups;
}
