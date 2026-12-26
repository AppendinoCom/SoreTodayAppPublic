import type { LiveExercise, LiveSet, LiveWorkout } from '../api/types';

/** Reading a workout in progress as `GET /v1/workouts/:id/sheet` lays it out. */

export const isWarmup = (line: { type: string }): boolean => line.type === 'warmup';
const isWorking = (line: { type: string }): boolean => line.type === 'working';
/** A drop set, partials, a hold: what extends the last working set. */
export const isExtension = (line: { type: string }): boolean => !isWarmup(line) && !isWorking(line);

/** The sets that count: everything but warm-ups. */
export const countedLines = (exercise: Pick<LiveExercise, 'lines'>): LiveSet[] =>
  exercise.lines.filter((line) => !isWarmup(line));

/** The lifter closed the exercise before its sets were all logged. */
export const isClosed = (exercise: LiveExercise): boolean =>
  exercise.skipped || exercise.completed_at !== null;

export function isComplete(exercise: LiveExercise): boolean {
  const counted = countedLines(exercise);
  return counted.length > 0 && counted.every((line) => line.logged !== null);
}

/** Nothing more to do in it. */
export const isSettled = (exercise: LiveExercise): boolean =>
  isClosed(exercise) || isComplete(exercise);

export interface SetPlace {
  type: string;
  set_index: number;
}

export const samePlace = (a: SetPlace, b: SetPlace): boolean =>
  a.type === b.type && a.set_index === b.set_index;

export const lineAt = (exercise: LiveExercise, place: SetPlace): LiveSet | undefined =>
  exercise.lines.find((line) => samePlace(line, place));

/**
 * The set the lifter is at: the first one not logged yet; none in a closed exercise. A warm-up left
 * out is behind them once a set that counts is logged.
 */
export function currentLine(exercise: LiveExercise): LiveSet | undefined {
  if (isClosed(exercise)) return undefined;
  const started = exercise.lines.some((line) => !isWarmup(line) && line.logged !== null);
  return exercise.lines.find((line) => line.logged === null && !(started && isWarmup(line)));
}

/** The exercise the workout is at: the first one with a plan and work left, else the first left. */
export function activeExercise(workout: LiveWorkout): LiveExercise | undefined {
  const left = workout.exercises.filter((exercise) => !isSettled(exercise));
  return left.find((exercise) => exercise.lines.length > 0) ?? left[0];
}

/** Names a set across the workout: its exercise and its place there. */
export const rowKey = (exerciseKey: string, place: SetPlace): string =>
  `${exerciseKey}|${place.type}|${place.set_index}`;

/** The place a set added to the exercise takes: after every set of the kind, those taken out too. */
export function nextIndex(exercise: LiveExercise, type: string): number {
  const shown = exercise.lines.filter((line) => line.type === type).map((line) => line.set_index);
  return Math.max(-1, ...shown, ...(exercise.removed_sets[type] ?? [])) + 1;
}

export const placeOf = (exercise: LiveExercise) => ({
  exercise_id: exercise.exercise_id,
  slot_id: exercise.slot_id,
});

export const livePath = (workoutId: string): string => `/workout/${encodeURIComponent(workoutId)}`;
