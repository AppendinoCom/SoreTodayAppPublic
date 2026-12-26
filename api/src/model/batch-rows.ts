import type { Batch } from '../engine/backup/backup-to-rows.js';
import { COLLECTIONS } from '../engine/sync/collections.js';
import type { Instant } from '../engine/sync/instant.js';
import type { IncomingRow, RowData } from '../engine/sync/rows.js';
import { ROW_DATA } from './rows.js';

/** The rows of a batch as the sync rules take them, checked; parents come before their children. */
export const rowsOfBatch = (batch: Batch): IncomingRow[] =>
  COLLECTIONS.flatMap((collection) =>
    (batch[collection] ?? []).map((row): IncomingRow => ({
      collection,
      id: row.id,
      updatedAt: row.updated_at as Instant,
      deleted: false,
      data: ROW_DATA[collection].parse(row.data) as RowData,
    })),
  );
