import { sql } from 'kysely';
import { groupBy } from '../engine/stats/log.js';
import type { Collection } from '../engine/sync/collections.js';
import { decodeRow, type DecodedRow } from '../model/decode.js';
import type { UserTransaction } from './user-scope.js';

/** The lifter's rows of a collection whose `column` is one of `ids`; deleted ones too unless `isLive`. */
export async function rowsBy<C extends Collection>(
  trx: UserTransaction,
  collection: C,
  column: string,
  ids: readonly string[],
  isLive = false,
): Promise<DecodedRow<C>[]> {
  if (ids.length === 0) return [];
  const live = isLive ? sql`and deleted_at is null` : sql``;
  const { rows } = await sql<Record<string, unknown>>`
    select * from ${sql.table(`app.${collection}`)}
    where ${sql.ref(column)} = any(${[...ids]}::text[]) ${live}`.execute(trx);
  return rows.map((row) => decodeRow(collection, row));
}

/** The live exercises of these workouts with their live sets, by workout and in their order. */
export async function loggedExercises(trx: UserTransaction, workoutIds: readonly string[]) {
  const exercises = await rowsBy(trx, 'workout_exercises', 'workout_id', workoutIds, true);
  const ids = exercises.map(({ id }) => id);
  const sets = groupBy(
    await rowsBy(trx, 'logged_sets', 'workout_exercise_id', ids, true),
    (set) => set.data.workout_exercise_id,
  );
  return groupBy(
    exercises
      .toSorted((a, b) => a.data.position - b.data.position)
      .map((row) => ({ row, sets: sets.get(row.id) ?? [] })),
    ({ row }) => row.data.workout_id,
  );
}
