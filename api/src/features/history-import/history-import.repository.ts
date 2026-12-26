import { sql } from 'kysely';
import { loggedExercises, rowsBy } from '../../db/rows-by.js';
import type { UserTransaction } from '../../db/user-scope.js';
import type { DecodedRow } from '../../model/decode.js';

/** A workout an earlier import brought, with everything that hangs under it. */
export interface StoredWorkout {
  /** Deleted as well: a deleted workout comes back when its file is taken in again. */
  row: DecodedRow<'workouts'>;
  /** Its live exercises, by their place. */
  exercises: { row: DecodedRow<'workout_exercises'>; sets: DecodedRow<'logged_sets'>[] }[];
}

/** What an import writes besides workouts. */
type StoredCollection =
  'exercises' | 'exercise_notes' | 'settings' | 'programs' | 'program_runs' | 'progress_resets';

export interface HistoryImportRepository {
  /** Which of these workouts are in the log. */
  liveWorkouts(trx: UserTransaction, ids: readonly string[]): Promise<Set<string>>;
  storedWorkouts(trx: UserTransaction, ids: readonly string[]): Promise<Map<string, StoredWorkout>>;
  /** The rows with these ids, deleted ones too. */
  storedRows<C extends StoredCollection>(
    trx: UserTransaction,
    collection: C,
    ids: readonly string[],
  ): Promise<Map<string, DecodedRow<C>>>;
}

export function createHistoryImportRepository(): HistoryImportRepository {
  return {
    async liveWorkouts(trx, ids) {
      if (ids.length === 0) return new Set();
      const { rows } = await sql<{ id: string }>`
        select id from app.workouts
        where id = any(${[...ids]}::text[]) and deleted_at is null`.execute(trx);
      return new Set(rows.map(({ id }) => id));
    },
    async storedWorkouts(trx, ids) {
      const workouts = await rowsBy(trx, 'workouts', 'id', ids);
      const exercises = await loggedExercises(
        trx,
        workouts.map(({ id }) => id),
      );
      return new Map(
        workouts.map((row) => [row.id, { row, exercises: exercises.get(row.id) ?? [] }]),
      );
    },
    async storedRows(trx, collection, ids) {
      const rows = await rowsBy(trx, collection, 'id', ids);
      return new Map(rows.map((row) => [row.id, row]));
    },
  };
}
