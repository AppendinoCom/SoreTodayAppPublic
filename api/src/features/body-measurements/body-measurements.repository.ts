import type { UserTransaction } from '../../db/user-scope.js';
import { decodeRow, type DecodedRow } from '../../model/decode.js';

export interface BodyMeasurementQuery {
  from?: string | undefined;
  to?: string | undefined;
  kind?: string | undefined;
  limit: number;
}

type Measurement = DecodedRow<'body_measurements'>;

export interface BodyMeasurementsRepository {
  /** Live measurements, latest day first. */
  list(trx: UserTransaction, query: BodyMeasurementQuery): Promise<Measurement[]>;
  /** The live measurement of a kind on a day; the latest written one if there are two. */
  onDay(trx: UserTransaction, day: string, kind: string): Promise<Measurement | null>;
  get(trx: UserTransaction, id: string): Promise<Measurement | null>;
  /** The whole log, oldest first, one of a kind a day as {@link onDay} picks it. */
  every(trx: UserTransaction): Promise<{ id: string; day: string; kind: string; value: number }[]>;
}

export function createBodyMeasurementsRepository(): BodyMeasurementsRepository {
  const live = (trx: UserTransaction) =>
    trx.selectFrom('body_measurements').selectAll().where('deleted_at', 'is', null);
  return {
    async list(trx, { from, to, kind, limit }) {
      let query = live(trx);
      if (from !== undefined) query = query.where('day', '>=', from);
      if (to !== undefined) query = query.where('day', '<=', to);
      if (kind !== undefined) query = query.where('kind', '=', kind);
      const rows = await query
        .orderBy('day', 'desc')
        .orderBy('kind')
        .orderBy('updated_at', 'desc')
        .limit(limit)
        .execute();
      return rows.map((row) => decodeRow('body_measurements', row));
    },
    async onDay(trx, day, kind) {
      const row = await live(trx)
        .where('day', '=', day)
        .where('kind', '=', kind)
        .orderBy('updated_at', 'desc')
        .executeTakeFirst();
      return row === undefined ? null : decodeRow('body_measurements', row);
    },
    async get(trx, id) {
      const row = await live(trx).where('id', '=', id).executeTakeFirst();
      return row === undefined ? null : decodeRow('body_measurements', row);
    },
    async every(trx) {
      const rows = await live(trx)
        .clearSelect()
        .select(['id', 'day', 'kind', 'value'])
        .orderBy('day')
        .orderBy('updated_at')
        .execute();
      return [...new Map(rows.map((row) => [`${row.day} ${row.kind}`, row])).values()];
    },
  };
}
