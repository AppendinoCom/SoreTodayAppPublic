import type {
  ExerciseInfo,
  InfoOf,
  LogSet,
  LogWorkout,
  ProgramPosition,
} from '../engine/stats/log.js';

/** Short ways to write a training log in the tests of the statistics. */

export const calendar = { utcOffsetMinutes: 0, firstWeekday: 1 };

export const set = (over: Partial<LogSet> = {}): LogSet => ({
  type: 'working',
  weight: 100,
  weightText: null,
  reps: 5,
  seconds: null,
  meters: null,
  rir: null,
  cardio: null,
  loggedAt: '2026-01-01T12:00:00Z',
  ...over,
});

export const sets = (count: number, over: Partial<LogSet> = {}): LogSet[] =>
  Array.from({ length: count }, () => set(over));

/** An hour of training at noon of a day. */
export function workout(
  day: string,
  exercises: Record<string, LogSet[]>,
  over: Partial<LogWorkout> = {},
): LogWorkout {
  return {
    id: `w-${day}`,
    startedAt: `${day}T12:00:00Z`,
    completedAt: `${day}T13:00:00Z`,
    pausedSeconds: 0,
    pausedAt: null,
    name: null,
    plan: null,
    position: null,
    exercises: Object.entries(exercises).map(([exerciseId, own]) => ({
      exerciseId,
      slotId: null,
      sets: own,
    })),
    ...over,
  };
}

export const position = (weekNumber: number, dayId: string, cycle = 1): ProgramPosition => ({
  programId: 'p',
  cycle,
  weekNumber,
  dayId,
});

const info = (over: Partial<ExerciseInfo>): ExerciseInfo => ({
  name: 'Exercise',
  primaryMuscles: [],
  secondaryMuscles: [],
  libraryId: null,
  inputMode: null,
  ...over,
});

const INFOS: Record<string, ExerciseInfo> = {
  bench: info({ name: 'Bench', primaryMuscles: ['Chest'], secondaryMuscles: ['Triceps'] }),
  squat: info({ name: 'Squat', primaryMuscles: ['Quads'], secondaryMuscles: ['Glutes'] }),
  dip: info({ name: 'Dip', primaryMuscles: ['Triceps'], secondaryMuscles: ['Chest'] }),
  run: info({ name: 'Run (Outdoor)', primaryMuscles: ['Cardio'], inputMode: 'distance' }),
};

export const infoOf: InfoOf = (id) => INFOS[id];
