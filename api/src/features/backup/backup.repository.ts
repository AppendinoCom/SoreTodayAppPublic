import { sql } from 'kysely';
import type { SyncedRows } from '../../engine/backup/rows-to-backup.js';
import { COLLECTIONS } from '../../engine/sync/collections.js';
import type { UserTransaction } from '../../db/user-scope.js';
import { decodeRow } from '../../model/decode.js';

export interface BackupRepository {
  /** Every live row of the lifter, by collection. */
  liveRows(trx: UserTransaction): Promise<SyncedRows>;
}

export function createBackupRepository(): BackupRepository {
  return {
    async liveRows(trx) {
      const rows: SyncedRows = {};
      for (const collection of COLLECTIONS) {
        const { rows: records } = await sql<Record<string, unknown>>`
          select * from ${sql.table(`app.${collection}`)} where deleted_at is null order by id`.execute(
          trx,
        );
        rows[collection] = records.map((record) => {
          const row = decodeRow(collection, record);
          return { id: row.id, updated_at: row.updatedAt, deleted: false, data: { ...row.data } };
        });
      }
      return rows;
    },
  };
}
