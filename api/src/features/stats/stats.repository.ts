import type { UserTransaction } from '../../db/user-scope.js';
import type { SetFacts } from '../../engine/stats/sets.js';

/** An exercise of a live workout with its live sets. */
export interface LoggedExercise {
  workoutId: string;
  startedAt: string;
  exerciseId: string;
  sets: SetFacts[];
}

export interface StatsRepository {
  /** Every time the lifter did an exercise, oldest first. */
  exerciseLog(trx: UserTransaction, exerciseId: string): Promise<LoggedExercise[]>;
  /** Everything logged in workouts started in `[from, to)`, oldest first. */
  logBetween(trx: UserTransaction, from: string, to: string): Promise<LoggedExercise[]>;
}

type Filter = { exerciseId: string } | { from: string; to: string };

async function logged(trx: UserTransaction, filter: Filter): Promise<LoggedExercise[]> {
  let query = trx
    .selectFrom('workout_exercises as we')
    .innerJoin('workouts as w', (join) =>
      join.onRef('w.user_id', '=', 'we.user_id').onRef('w.id', '=', 'we.workout_id'),
    )
    .select([
      'we.id as id',
      'we.workout_id as workout_id',
      'we.exercise_id as exercise_id',
      'w.started_at as started_at',
    ])
    .where('we.deleted_at', 'is', null)
    .where('w.deleted_at', 'is', null);
  query =
    'exerciseId' in filter
      ? query.where('we.exercise_id', '=', filter.exerciseId)
      : query.where('w.started_at', '>=', filter.from).where('w.started_at', '<', filter.to);
  const exercises = await query.orderBy('w.started_at').orderBy('we.position').execute();
  if (exercises.length === 0) return [];
  const sets = await trx
    .selectFrom('logged_sets')
    .select(['workout_exercise_id', 'type', 'weight', 'weight_text', 'reps', 'seconds', 'meters'])
    .where('deleted_at', 'is', null)
    .where(
      'workout_exercise_id',
      'in',
      exercises.map((e) => e.id),
    )
    .orderBy('set_index')
    .execute();
  return exercises.map((exercise) => ({
    workoutId: exercise.workout_id,
    startedAt: exercise.started_at,
    exerciseId: exercise.exercise_id,
    sets: sets
      .filter((set) => set.workout_exercise_id === exercise.id)
      .map((set) => ({
        type: set.type,
        weight: set.weight,
        weightText: set.weight_text,
        reps: set.reps,
        seconds: set.seconds,
        meters: set.meters,
      })),
  }));
}

export function createStatsRepository(): StatsRepository {
  return {
    exerciseLog: (trx, exerciseId) => logged(trx, { exerciseId }),
    logBetween: (trx, from, to) => logged(trx, { from, to }),
  };
}
