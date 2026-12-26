import type { UserTransaction } from '../../db/user-scope.js';
import { parseInstant, type Instant } from '../../engine/sync/instant.js';
import { decodeRow, type DecodedRow } from '../../model/decode.js';

export interface RoutinesRepository {
  /** Live routines in the lifter's order. */
  list(trx: UserTransaction): Promise<DecodedRow<'routines'>[]>;
  get(trx: UserTransaction, id: string): Promise<DecodedRow<'routines'> | null>;
  /** When a workout was last started from each of the routines, by id; begun is enough. */
  lastTrained(trx: UserTransaction, ids: readonly string[]): Promise<ReadonlyMap<string, Instant>>;
}

export function createRoutinesRepository(): RoutinesRepository {
  const live = (trx: UserTransaction) =>
    trx.selectFrom('routines').selectAll().where('deleted_at', 'is', null);
  return {
    async list(trx) {
      const rows = await live(trx).orderBy('sort_order').orderBy('id').execute();
      return rows.map((row) => decodeRow('routines', row));
    },
    async get(trx, id) {
      const row = await live(trx).where('id', '=', id).executeTakeFirst();
      return row === undefined ? null : decodeRow('routines', row);
    },
    async lastTrained(trx, ids) {
      if (ids.length === 0) return new Map();
      const rows = await trx
        .selectFrom('workouts')
        .select(({ fn }) => ['routine_id', fn.max('started_at').as('at')])
        .where('deleted_at', 'is', null)
        .where('routine_id', 'in', [...ids])
        .groupBy('routine_id')
        .execute();
      return new Map(rows.map((row) => [row.routine_id!, parseInstant(row.at)!]));
    },
  };
}
