import type { UserTransaction } from '../../db/user-scope.js';
import { decodeRow, type DecodedRow } from '../../model/decode.js';

export interface TrainingProfileRepository {
  /** The stored setting row, deleted or not; null when it was never written. */
  get(trx: UserTransaction, key: string): Promise<DecodedRow<'settings'> | null>;
}

export function createTrainingProfileRepository(): TrainingProfileRepository {
  return {
    async get(trx, key) {
      const row = await trx
        .selectFrom('settings')
        .selectAll()
        .where('id', '=', key)
        .executeTakeFirst();
      return row === undefined ? null : decodeRow('settings', row);
    },
  };
}
