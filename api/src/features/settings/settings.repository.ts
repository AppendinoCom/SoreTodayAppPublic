import type { UserTransaction } from '../../db/user-scope.js';
import { decodeRow, type DecodedRow } from '../../model/decode.js';

export interface SettingsRepository {
  list(trx: UserTransaction): Promise<DecodedRow<'settings'>[]>;
  byIds(trx: UserTransaction, ids: readonly string[]): Promise<DecodedRow<'settings'>[]>;
}

export function createSettingsRepository(): SettingsRepository {
  return {
    async list(trx) {
      const rows = await trx
        .selectFrom('settings')
        .selectAll()
        .where('deleted_at', 'is', null)
        .orderBy('id')
        .execute();
      return rows.map((row) => decodeRow('settings', row));
    },
    async byIds(trx, ids) {
      if (ids.length === 0) return [];
      const rows = await trx
        .selectFrom('settings')
        .selectAll()
        .where('deleted_at', 'is', null)
        .where('id', 'in', [...ids])
        .execute();
      return rows.map((row) => decodeRow('settings', row));
    },
  };
}
