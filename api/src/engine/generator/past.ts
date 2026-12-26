import type { LogExercise, LogSet, LogWorkout } from '../stats/log.js';
import { isWorkSet } from '../stats/sets.js';
import type { EarlierSession } from '../workout/previous-values.js';
import type { DoneSet } from '../workout/sheet-types.js';

/** The training log as the generator reads it: the statistics' log with each set's own place. */

export type PastSet = LogSet & DoneSet;

export interface PastWorkout extends LogWorkout {
  /** Made lighter for the day's Readiness: neither progress nor a miss. */
  madeLighter: boolean;
  exercises: (Omit<LogExercise, 'sets'> & { sets: PastSet[] })[];
}

/** How well the lifter knows an exercise (the app's `ExerciseUse`). */
export interface ExerciseUse {
  /** Workouts with at least one work set of it. */
  sessions: number;
  /** Milliseconds. */
  lastAt: number;
}

/** What the lifter has trained, by exercise. */
export function exerciseUse(workouts: readonly PastWorkout[]): Map<string, ExerciseUse> {
  const use = new Map<string, ExerciseUse>();
  for (const { startedAt, exercises } of workouts) {
    const at = Date.parse(startedAt);
    const trained = exercises.filter(({ sets }) => sets.some(isWorkSet));
    for (const id of new Set(trained.map(({ exerciseId }) => exerciseId))) {
      const known = use.get(id);
      use.set(id, {
        sessions: (known?.sessions ?? 0) + 1,
        lastAt: Math.max(known?.lastAt ?? at, at),
      });
    }
  }
  return use;
}

/** Every workout an exercise was in, the sets of each slot apart. */
export const sessionsOf = (workouts: readonly PastWorkout[], exerciseId: string) =>
  workouts.flatMap(({ startedAt, madeLighter, exercises }) =>
    exercises
      .filter((exercise) => exercise.exerciseId === exerciseId)
      .map(({ slotId, sets }): EarlierSession<PastSet> => ({
        ...{ at: startedAt, slotId, sets, madeLighter },
        weekKind: 'normal',
      })),
  );
