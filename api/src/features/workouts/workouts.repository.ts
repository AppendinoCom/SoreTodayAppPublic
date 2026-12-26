import type { UserTransaction } from '../../db/user-scope.js';
import { decodeRow, type DecodedRow } from '../../model/decode.js';

export interface WorkoutPage {
  /** Exclusive: workouts started before this one, by start and then id. */
  before?: { startedAt: string; id: string } | undefined;
  limit: number;
  /** Started at or after this moment, ISO. */
  since?: string | undefined;
  /** Started before this moment, ISO. */
  until?: string | undefined;
}

export interface WorkoutTree {
  workout: DecodedRow<'workouts'>;
  exercises: { exercise: DecodedRow<'workout_exercises'>; sets: DecodedRow<'logged_sets'>[] }[];
}

export interface WorkoutsRepository {
  /** Live workouts, latest start first. */
  list(trx: UserTransaction, page: WorkoutPage): Promise<WorkoutTree[]>;
  get(trx: UserTransaction, id: string): Promise<WorkoutTree | null>;
}

async function trees(
  trx: UserTransaction,
  workouts: DecodedRow<'workouts'>[],
): Promise<WorkoutTree[]> {
  if (workouts.length === 0) return [];
  const exercises = (
    await trx
      .selectFrom('workout_exercises')
      .selectAll()
      .where('deleted_at', 'is', null)
      .where(
        'workout_id',
        'in',
        workouts.map((w) => w.id),
      )
      .orderBy('position')
      .orderBy('id')
      .execute()
  ).map((row) => decodeRow('workout_exercises', row));
  const sets =
    exercises.length === 0
      ? []
      : (
          await trx
            .selectFrom('logged_sets')
            .selectAll()
            .where('deleted_at', 'is', null)
            .where(
              'workout_exercise_id',
              'in',
              exercises.map((e) => e.id),
            )
            .orderBy('logged_at')
            .orderBy('id')
            .execute()
        ).map((row) => decodeRow('logged_sets', row));
  return workouts.map((workout) => ({
    workout,
    exercises: exercises
      .filter((exercise) => exercise.data.workout_id === workout.id)
      .map((exercise) => ({
        exercise,
        sets: sets.filter((set) => set.data.workout_exercise_id === exercise.id),
      })),
  }));
}

export function createWorkoutsRepository(): WorkoutsRepository {
  return {
    async list(trx, { before, limit, since, until }) {
      let query = trx.selectFrom('workouts').selectAll().where('deleted_at', 'is', null);
      if (before !== undefined) {
        query = query.where((eb) =>
          eb.or([
            eb('started_at', '<', before.startedAt),
            eb.and([eb('started_at', '=', before.startedAt), eb('id', '<', before.id)]),
          ]),
        );
      }
      if (since !== undefined) query = query.where('started_at', '>=', since);
      if (until !== undefined) query = query.where('started_at', '<', until);
      const rows = await query
        .orderBy('started_at', 'desc')
        .orderBy('id', 'desc')
        .limit(limit)
        .execute();
      return trees(
        trx,
        rows.map((row) => decodeRow('workouts', row)),
      );
    },
    async get(trx, id) {
      const row = await trx
        .selectFrom('workouts')
        .selectAll()
        .where('id', '=', id)
        .where('deleted_at', 'is', null)
        .executeTakeFirst();
      if (row === undefined) return null;
      const [tree] = await trees(trx, [decodeRow('workouts', row)]);
      return tree ?? null;
    },
  };
}
