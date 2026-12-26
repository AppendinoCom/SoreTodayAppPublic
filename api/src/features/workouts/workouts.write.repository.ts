import type { UserTransaction } from '../../db/user-scope.js';
import { decodeRow, type DecodedRow } from '../../model/decode.js';

/** Reads the write endpoints need: live rows only. */
export interface WorkoutWritesRepository {
  workout(trx: UserTransaction, id: string): Promise<DecodedRow<'workouts'> | null>;
  exercise(trx: UserTransaction, id: string): Promise<DecodedRow<'workout_exercises'> | null>;
  set(trx: UserTransaction, id: string): Promise<DecodedRow<'logged_sets'> | null>;
  /** Live exercises of a workout, in their order. */
  exercisesOf(trx: UserTransaction, workoutId: string): Promise<DecodedRow<'workout_exercises'>[]>;
  /** Live sets of a whole workout. */
  setsOfWorkout(trx: UserTransaction, workoutId: string): Promise<DecodedRow<'logged_sets'>[]>;
  /** Live sets of a workout exercise. */
  setsOf(trx: UserTransaction, workoutExerciseId: string): Promise<DecodedRow<'logged_sets'>[]>;
}

async function setsOfWorkout(trx: UserTransaction, workoutId: string) {
  const rows = await trx
    .selectFrom('logged_sets')
    .selectAll()
    .where('deleted_at', 'is', null)
    .where('workout_exercise_id', 'in', (query) =>
      query
        .selectFrom('workout_exercises')
        .select('id')
        .where('workout_id', '=', workoutId)
        .where('deleted_at', 'is', null),
    )
    .execute();
  return rows.map((row) => decodeRow('logged_sets', row));
}

export function createWorkoutWritesRepository(): WorkoutWritesRepository {
  return {
    async workout(trx, id) {
      const row = await trx
        .selectFrom('workouts')
        .selectAll()
        .where('id', '=', id)
        .where('deleted_at', 'is', null)
        .executeTakeFirst();
      return row === undefined ? null : decodeRow('workouts', row);
    },
    async exercise(trx, id) {
      const row = await trx
        .selectFrom('workout_exercises')
        .selectAll()
        .where('id', '=', id)
        .where('deleted_at', 'is', null)
        .executeTakeFirst();
      return row === undefined ? null : decodeRow('workout_exercises', row);
    },
    async set(trx, id) {
      const row = await trx
        .selectFrom('logged_sets')
        .selectAll()
        .where('id', '=', id)
        .where('deleted_at', 'is', null)
        .executeTakeFirst();
      return row === undefined ? null : decodeRow('logged_sets', row);
    },
    async exercisesOf(trx, workoutId) {
      const rows = await trx
        .selectFrom('workout_exercises')
        .selectAll()
        .where('workout_id', '=', workoutId)
        .where('deleted_at', 'is', null)
        .orderBy('position')
        .orderBy('id')
        .execute();
      return rows.map((row) => decodeRow('workout_exercises', row));
    },
    setsOfWorkout,
    async setsOf(trx, workoutExerciseId) {
      const rows = await trx
        .selectFrom('logged_sets')
        .selectAll()
        .where('workout_exercise_id', '=', workoutExerciseId)
        .where('deleted_at', 'is', null)
        .orderBy('set_index')
        .execute();
      return rows.map((row) => decodeRow('logged_sets', row));
    },
  };
}
