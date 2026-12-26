import type { UserTransaction } from '../../db/user-scope.js';
import { decodeRow, type DecodedRow } from '../../model/decode.js';

export interface GymsRepository {
  list(trx: UserTransaction): Promise<DecodedRow<'gyms'>[]>;
  /** The settings of these keys that are set, by key. */
  settings(
    trx: UserTransaction,
    keys: readonly string[],
  ): Promise<Map<string, DecodedRow<'settings'>>>;
}

export function createGymsRepository(): GymsRepository {
  return {
    async list(trx) {
      const rows = await trx
        .selectFrom('gyms')
        .selectAll()
        .where('deleted_at', 'is', null)
        .orderBy('position')
        .orderBy('id')
        .execute();
      return rows.map((row) => decodeRow('gyms', row));
    },
    async settings(trx, keys) {
      const rows = await trx
        .selectFrom('settings')
        .selectAll()
        .where('id', 'in', [...keys])
        .where('deleted_at', 'is', null)
        .execute();
      return new Map(rows.map((row) => [row.id, decodeRow('settings', row)]));
    },
  };
}
