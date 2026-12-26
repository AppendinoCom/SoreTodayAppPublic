import { sql } from 'kysely';
import type { UserTransaction } from '../../db/user-scope.js';
import { decodeRow, type DecodedRow } from '../../model/decode.js';

type PlannedSession = DecodedRow<'planned_sessions'>;

export interface PlannedSessionsRepository {
  /** Live items of the weekly plan from `from` to `to` (both counted), by day and place. */
  between(trx: UserTransaction, from: string, to: string): Promise<PlannedSession[]>;
  get(trx: UserTransaction, id: string): Promise<PlannedSession | null>;
  /** Live templates of weekly series that start on `to` or before. */
  templates(trx: UserTransaction, to: string): Promise<PlannedSession[]>;
  /** Ids of live items that stand for one week of a series. */
  changedIds(trx: UserTransaction): Promise<Set<string>>;
  /** Those of the workouts `ids` that are still in the log. */
  workoutsOf(trx: UserTransaction, ids: readonly string[]): Promise<Set<string>>;
}

export function createPlannedSessionsRepository(): PlannedSessionsRepository {
  const live = (trx: UserTransaction) =>
    trx.selectFrom('planned_sessions').selectAll().where('deleted_at', 'is', null);
  return {
    async between(trx, from, to) {
      const rows = await live(trx)
        .where('day', '>=', from)
        .where('day', '<=', to)
        .orderBy('day')
        .orderBy('sort_order')
        .orderBy('id')
        .execute();
      return rows.map((row) => decodeRow('planned_sessions', row));
    },
    async get(trx, id) {
      const row = await live(trx).where('id', '=', id).executeTakeFirst();
      return row === undefined ? null : decodeRow('planned_sessions', row);
    },
    async templates(trx, to) {
      const rows = await live(trx)
        .where('day', '<=', to)
        .where(sql<boolean>`document->'activity'->'repeat'->>'every' = 'week'`)
        .execute();
      return rows.map((row) => decodeRow('planned_sessions', row));
    },
    async changedIds(trx) {
      const rows = await trx
        .selectFrom('planned_sessions')
        .select('id')
        .where('deleted_at', 'is', null)
        .where(sql<boolean>`document ? 'seriesId'`)
        .execute();
      return new Set(rows.map((row) => row.id));
    },
    async workoutsOf(trx, ids) {
      if (ids.length === 0) return new Set();
      const rows = await trx
        .selectFrom('workouts')
        .select('id')
        .where('id', 'in', [...ids])
        .where('deleted_at', 'is', null)
        .execute();
      return new Set(rows.map((row) => row.id));
    },
  };
}
