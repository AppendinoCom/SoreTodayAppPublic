import type { UserTransaction } from '../../db/user-scope.js';
import { decodeRow, type DecodedRow } from '../../model/decode.js';

export interface BodyWeightRange {
  from?: string | undefined;
  to?: string | undefined;
  limit: number;
}

export interface BodyWeightsRepository {
  /** Live weigh-ins, latest day first. */
  list(trx: UserTransaction, range: BodyWeightRange): Promise<DecodedRow<'body_weights'>[]>;
  /** The live weigh-in of a day; the latest written one if two devices made one each. */
  onDay(trx: UserTransaction, day: string): Promise<DecodedRow<'body_weights'> | null>;
  get(trx: UserTransaction, id: string): Promise<DecodedRow<'body_weights'> | null>;
  /** The whole log, oldest first, one weigh-in a day as {@link onDay} picks it. */
  everyDay(trx: UserTransaction): Promise<{ id: string; day: string; kilograms: number }[]>;
  /** The weight the lifter set as their goal in the settings, kilograms; null without one. */
  goal(trx: UserTransaction): Promise<number | null>;
}

export function createBodyWeightsRepository(): BodyWeightsRepository {
  const live = (trx: UserTransaction) =>
    trx.selectFrom('body_weights').selectAll().where('deleted_at', 'is', null);
  return {
    async list(trx, { from, to, limit }) {
      let query = live(trx);
      if (from !== undefined) query = query.where('day', '>=', from);
      if (to !== undefined) query = query.where('day', '<=', to);
      const rows = await query
        .orderBy('day', 'desc')
        .orderBy('updated_at', 'desc')
        .limit(limit)
        .execute();
      return rows.map((row) => decodeRow('body_weights', row));
    },
    async onDay(trx, day) {
      const row = await live(trx)
        .where('day', '=', day)
        .orderBy('updated_at', 'desc')
        .executeTakeFirst();
      return row === undefined ? null : decodeRow('body_weights', row);
    },
    async get(trx, id) {
      const row = await live(trx).where('id', '=', id).executeTakeFirst();
      return row === undefined ? null : decodeRow('body_weights', row);
    },
    async everyDay(trx) {
      const rows = await live(trx)
        .clearSelect()
        .select(['id', 'day', 'kilograms'])
        .orderBy('day')
        .orderBy('updated_at')
        .execute();
      return [...new Map(rows.map((row) => [row.day, row])).values()];
    },
    async goal(trx) {
      const row = await trx
        .selectFrom('settings')
        .select('value')
        .where('id', '=', 'bodyWeightGoal')
        .where('deleted_at', 'is', null)
        .executeTakeFirst();
      return typeof row?.value === 'number' && row.value > 0 ? row.value : null;
    },
  };
}
