import type { UserTransaction } from '../../../db/user-scope.js';
import { decodeRow, type DecodedRow } from '../../../model/decode.js';

/** An exercise as the last workout it was logged in has it. */
export interface LastTime {
  exerciseId: string;
  workoutId: string;
  startedAt: string;
  programId: string | null;
  cycle: number | null;
  weekNumber: number | null;
  sets: DecodedRow<'logged_sets'>[];
}

/** The newest row with a logged set of each exercise, in the workouts begun before `before`. */
const lastRows = (trx: UserTransaction, exerciseIds: readonly string[], before: string) =>
  trx
    .selectFrom('workout_exercises as e')
    .innerJoin('workouts as w', (join) =>
      join.onRef('w.id', '=', 'e.workout_id').onRef('w.user_id', '=', 'e.user_id'),
    )
    .distinctOn('e.exercise_id')
    .select(['e.id', 'e.exercise_id', 'e.workout_id'])
    .select(['w.started_at', 'w.program_id', 'w.cycle', 'w.week_number'])
    .where('e.deleted_at', 'is', null)
    .where('w.deleted_at', 'is', null)
    .where('e.exercise_id', 'in', [...exerciseIds])
    .where('w.started_at', '<', before)
    .where((where) =>
      where.exists(
        where
          .selectFrom('logged_sets as s')
          .select('s.id')
          .whereRef('s.workout_exercise_id', '=', 'e.id')
          .whereRef('s.user_id', '=', 'e.user_id')
          .where('s.deleted_at', 'is', null),
      ),
    )
    .orderBy('e.exercise_id')
    .orderBy('w.started_at', 'desc')
    .orderBy('e.position')
    .execute();

/** What was logged of each exercise the last time before `before`; one never logged is left out. */
export async function lastTimes(
  trx: UserTransaction,
  exerciseIds: readonly string[],
  before: string,
): Promise<LastTime[]> {
  const rows = await lastRows(trx, exerciseIds, before);
  if (rows.length === 0) return [];
  const ids = rows.map((row) => row.id);
  const sets = (
    await trx
      .selectFrom('logged_sets')
      .selectAll()
      .where('deleted_at', 'is', null)
      .where('workout_exercise_id', 'in', ids)
      .execute()
  ).map((row) => decodeRow('logged_sets', row));
  return rows.map((row) => ({
    exerciseId: row.exercise_id,
    workoutId: row.workout_id,
    startedAt: row.started_at,
    programId: row.program_id,
    cycle: row.cycle,
    weekNumber: row.week_number,
    sets: sets.filter((set) => set.data.workout_exercise_id === row.id),
  }));
}
