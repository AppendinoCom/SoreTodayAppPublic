import { ZodError } from 'zod';
import { RowConflictError, type RowWriter } from '../../db/row-writer.js';
import type { UserScope } from '../../db/user-scope.js';
import { backupToBatch } from '../../engine/backup/backup-to-rows.js';
import type { AppBackup } from '../../engine/backup/backup-format.js';
import { rowsToBackup } from '../../engine/backup/rows-to-backup.js';
import { COLLECTIONS } from '../../engine/sync/collections.js';
import { instantOf, type Instant } from '../../engine/sync/instant.js';
import type { IncomingRow, RowData } from '../../engine/sync/rows.js';
import { ROW_DATA } from '../../model/rows.js';
import { ApiError } from '../../plugins/api-error.js';
import type { BackupRepository } from './backup.repository.js';

export interface BackupImportResult {
  imported_rows: number;
  unchanged_rows: number;
}

export interface BackupService {
  /** Everything the server holds for the lifter, as the app's backup file. */
  export(userId: string): Promise<AppBackup>;
  /**
   * Imports an app backup as one batch through the sync rules; a conflict with newer rows on the
   * server rolls the whole import back.
   */
  import(userId: string, backup: AppBackup): Promise<BackupImportResult>;
}

function rowsOf(backup: AppBackup): IncomingRow[] {
  const batch = backupToBatch(backup);
  return COLLECTIONS.flatMap((collection) =>
    (batch[collection] ?? []).map((row): IncomingRow => ({
      collection,
      id: row.id,
      updatedAt: row.updated_at as Instant,
      deleted: false,
      // The file has no ids for what is in a workout: it takes the place of what is there.
      ...(collection === 'workouts' && { whole: true }),
      // The same schema a pushed or stored row passes: checks the columns and normalizes instants.
      data: ROW_DATA[collection].parse(row.data) as RowData,
    })),
  );
}

export function createBackupService(
  scope: UserScope,
  repository: BackupRepository,
  now: () => Date,
  writer: RowWriter,
): BackupService {
  return {
    export: (userId) =>
      scope(userId, async (trx) => rowsToBackup(await repository.liveRows(trx), instantOf(now()))),
    import: (userId, backup) =>
      scope(userId, async (trx) => {
        let rows: IncomingRow[];
        try {
          rows = rowsOf(backup);
        } catch (error) {
          if (error instanceof ZodError)
            throw new ApiError(
              400,
              'invalid_backup',
              'The backup contains data the server cannot read',
            );
          throw error;
        }
        const outcomes = await writer(trx, userId, rows);
        let importedRows = 0;
        let unchangedRows = 0;
        for (const outcome of outcomes) {
          if (outcome.status === 'applied') importedRows += 1;
          else if (outcome.status === 'unchanged') unchangedRows += 1;
          else if (outcome.reason === 'adjusted' && !outcome.current?.deleted) importedRows += 1;
          else if (outcome.reason === 'stale' || outcome.reason === 'adjusted')
            throw new ApiError(
              409,
              'backup_conflict',
              'The account already has newer data that would be overwritten by this backup',
            );
          else throw new RowConflictError(outcome.reason);
        }
        return { imported_rows: importedRows, unchanged_rows: unchangedRows };
      }),
  };
}
