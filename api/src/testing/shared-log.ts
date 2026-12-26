import type { ExerciseInfo, InfoOf, LogSet, LogWorkout } from '../engine/stats/log.js';

/** Workouts and exercises as the shared cases of `/fixtures` write them. */

interface CaseSet extends Partial<LogSet> {
  type: string;
  /** How many alike sets this stands for. */
  times?: number;
}

export interface CaseWorkout {
  id: string;
  startedAt: string;
  completedAt?: string | null;
  week?: number;
  exercises: { exerciseId: string; sets: CaseSet[] }[];
}

export type CaseExercises = Record<string, Partial<ExerciseInfo>>;

const setsOf = (sets: CaseSet[], loggedAt: string): LogSet[] =>
  sets.flatMap(({ times = 1, ...set }) =>
    Array.from({ length: times }, () => ({
      weight: null,
      weightText: null,
      reps: null,
      seconds: null,
      meters: null,
      rir: null,
      cardio: null,
      loggedAt,
      ...set,
    })),
  );

export const logOf = (workouts: CaseWorkout[]): LogWorkout[] =>
  workouts.map(({ id, startedAt, completedAt = null, week, exercises }) => ({
    id,
    startedAt,
    completedAt,
    pausedSeconds: 0,
    pausedAt: null,
    name: null,
    plan: null,
    position:
      week === undefined ? null : { programId: 'p', cycle: 1, weekNumber: week, dayId: 'd' },
    exercises: exercises.map(({ exerciseId, sets }) => ({
      exerciseId,
      slotId: null,
      sets: setsOf(sets, startedAt),
    })),
  }));

export const infosOf =
  (exercises: CaseExercises): InfoOf =>
  (id) => {
    const known = exercises[id];
    return known === undefined
      ? undefined
      : {
          name: id,
          primaryMuscles: [],
          secondaryMuscles: [],
          libraryId: null,
          inputMode: null,
          ...known,
        };
  };
