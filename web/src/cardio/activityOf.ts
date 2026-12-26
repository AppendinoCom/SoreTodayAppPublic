import type { Workout, WorkoutExercise } from '../api/types';
import type { CardioActivity } from './types';

type LoggedRow = Pick<WorkoutExercise, 'exercise_id' | 'sets'>;

/** The way an exercise of a workout is done as cardio; null for lifting. */
export type ActivityFor = (row: LoggedRow) => CardioActivity | null;

/** Its sets say it was cardio: one has a distance (the app's `isCardioExercise`) or its details. */
const hasCardioSet = ({ sets }: LoggedRow): boolean =>
  sets.some(({ meters, cardio }) => meters !== null || cardio !== null);

/**
 * The way an exercise is done as cardio: the catalogue's activity, or for one of the lifter's own
 * logged by distance what any activity has. Null for lifting.
 */
export function activityOf(
  row: LoggedRow,
  activities: readonly CardioActivity[],
  inputMode: string | null | undefined,
): CardioActivity | null {
  const known = activities.find(({ exercise_id }) => exercise_id === row.exercise_id);
  if (known) return known;
  const isCardio = inputMode === 'distance' || hasCardioSet(row);
  const other = activities.find(({ id }) => id === 'other');
  return isCardio && other ? { ...other, has_distance: true, pace_style: 'perDistance' } : null;
}

/** Every exercise done was cardio: the workout reads as a session, not as sets. */
export function isCardioOnly(
  { exercises }: Pick<Workout, 'exercises'>,
  activityFor: ActivityFor,
): boolean {
  const done = exercises.filter((row) => row.sets.length > 0);
  return done.length > 0 && done.every((row) => hasCardioSet(row) || activityFor(row) !== null);
}
