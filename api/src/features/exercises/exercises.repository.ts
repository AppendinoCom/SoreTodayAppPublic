import type { UserTransaction } from '../../db/user-scope.js';
import { parseInstant, type Instant } from '../../engine/sync/instant.js';
import { decodeRow, type DecodedRow } from '../../model/decode.js';

export interface ExercisesRepository {
  /** Live exercises of the lifter, by name. */
  list(trx: UserTransaction): Promise<DecodedRow<'exercises'>[]>;
  get(trx: UserTransaction, id: string): Promise<DecodedRow<'exercises'> | null>;
  /** Where the counting for tips begins, and when that was last written, taken back or not. */
  reference(
    trx: UserTransaction,
    id: string,
  ): Promise<{ countsFrom: Instant | null; writtenAt: Instant | null }>;
  byIds(trx: UserTransaction, ids: readonly string[]): Promise<DecodedRow<'exercises'>[]>;
}

export function createExercisesRepository(): ExercisesRepository {
  const live = (trx: UserTransaction) =>
    trx.selectFrom('exercises').selectAll().where('deleted_at', 'is', null);
  return {
    async list(trx) {
      const rows = await live(trx).orderBy('name').orderBy('id').execute();
      return rows.map((row) => decodeRow('exercises', row));
    },
    async byIds(trx, ids) {
      if (ids.length === 0) return [];
      const rows = await live(trx)
        .where('id', 'in', [...ids])
        .execute();
      return rows.map((row) => decodeRow('exercises', row));
    },
    async get(trx, id) {
      const row = await live(trx).where('id', '=', id).executeTakeFirst();
      return row === undefined ? null : decodeRow('exercises', row);
    },
    async reference(trx, id) {
      const row = await trx
        .selectFrom('progress_resets')
        .select(['reset_at', 'updated_at', 'deleted_at'])
        .where('id', '=', id)
        .executeTakeFirst();
      if (row === undefined) return { countsFrom: null, writtenAt: null };
      return {
        countsFrom: row.deleted_at === null ? parseInstant(row.reset_at) : null,
        writtenAt: parseInstant(row.updated_at),
      };
    },
  };
}
