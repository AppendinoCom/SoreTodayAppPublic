import { instantOf, later, nextMicrosecond, type Instant } from '../engine/sync/instant.js';
import type { Collection } from '../engine/sync/collections.js';
import type { IncomingRow, Outcome, RowData } from '../engine/sync/rows.js';
import type { UserTransaction } from './user-scope.js';

/**
 * Writes rows through the sync rules inside a transaction the caller already holds. The REST
 * writes, the MCP server and every other non-device client are just one more "device": their
 * rows get change numbers, other devices pull them, conflicts are settled the same way.
 */
export type RowWriter = (
  trx: UserTransaction,
  userId: string,
  rows: readonly IncomingRow[],
) => Promise<Outcome[]>;

/** What a lifter can delete for good: their training history, their wellness data, all they have. */
export const ERASED_PARTS = ['history', 'wellness', 'everything'] as const;
export type ErasedPart = (typeof ERASED_PARTS)[number];

/** Erases the content of rows that are deleted; devices still see them as deleted. */
export type DeletedEraser = (
  trx: UserTransaction,
  userId: string,
  parts: readonly ErasedPart[],
) => Promise<void>;

/** A row the sync rules did not take as sent (an older write than the server's, a missing parent). */
export class RowConflictError extends Error {
  constructor(readonly reason: string) {
    super(`The server holds a newer or conflicting version (${reason})`);
    this.name = 'RowConflictError';
  }
}

/** A whole live row or a deletion, written at `at`. */
export const liveRow = (
  collection: Collection,
  id: string,
  at: Instant,
  data: RowData,
): IncomingRow => ({ collection, id, updatedAt: at, deleted: false, data });

export const deletedRow = (collection: Collection, id: string, at: Instant): IncomingRow => ({
  collection,
  id,
  updatedAt: at,
  deleted: true,
});

/** Writes rows and throws {@link RowConflictError} when one was not taken; `adjusted` is taken. */
export async function writeThrough(
  writer: RowWriter,
  trx: UserTransaction,
  userId: string,
  rows: readonly IncomingRow[],
): Promise<void> {
  const outcomes = await writer(trx, userId, rows);
  for (const outcome of outcomes) {
    if (outcome.status === 'rejected' && outcome.reason !== 'adjusted')
      throw new RowConflictError(outcome.reason);
  }
}

/** The clock of the write services, as an instant. */
export const instantNow = (now: () => Date): Instant => instantOf(now());

/**
 * The moment to write a change of stored rows at: now, or a microsecond after the latest of them
 * when that is not earlier. Two changes of one row within the clock's resolution would otherwise
 * tie, and on a tie the sync rules keep the stored row.
 */
export function writeMoment(now: () => Date, ...stored: Instant[]): Instant {
  return stored.reduce((at, time) => later(at, nextMicrosecond(time)), instantNow(now));
}
