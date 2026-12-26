import type { Collection } from './collections.js';
import { orderOf } from './collections.js';
import type { Instant } from './instant.js';

/** The fields of a row besides the ones every row has; plain JSON. */
export type RowData = Readonly<Record<string, unknown>>;

export interface RowRef {
  collection: Collection;
  id: string;
}

/** A row as the server holds it. A deleted row keeps its data, so it can come back. */
export interface StoredRow extends RowRef {
  /** When it was last written, by the writer's clock, never later than the server's. */
  updatedAt: Instant;
  deleted: boolean;
  data: RowData;
  /**
   * A deleted workout or program whose content is gone for good, with all that hung under it: the
   * lifter deleted their history, or everything. Only one sent again whole brings it back.
   */
  erased?: boolean;
}

/**
 * A row as a device sends it: its present state, or the news that it was deleted. `whole` says that
 * everything the device has under the row comes in the same batch; `made`, that the server wrote the
 * row itself, so it can bring an erased one back alone.
 */
export type IncomingRow = RowRef & { updatedAt: Instant } & (
    { deleted: false; data: RowData; whole?: boolean; made?: boolean } | { deleted: true }
  );

export type RowKey = string;

export function keyOf(ref: RowRef): RowKey {
  return `${ref.collection}/${ref.id}`;
}

/** Sorts rows so that parents come before their children; rows of one collection keep their order. */
export function parentsFirst<Row extends RowRef>(rows: readonly Row[]): Row[] {
  return rows
    .map((row, index) => ({ row, index }))
    .sort((a, b) => orderOf(a.row.collection) - orderOf(b.row.collection) || a.index - b.index)
    .map((entry) => entry.row);
}

/**
 * Why the server did not take a row as sent:
 * - `stale`: the server's row was written at the same moment or later;
 * - `missing_parent`: the row hangs under a row the server does not have;
 * - `has_newer_child`: a deletion older than something written under the row;
 * - `adjusted`: taken, but the server changed it to fit the rest (a set logged twice in one place
 *   moved to the next free place, a second active program run put aside).
 * - `managed_read_only`: the lifter has a coach, who owns the training plan; the device takes the
 *   server's row back instead (or drops its unsent row when the server has none);
 * - `erased`: the row is, or hangs under, a workout or a program whose content the server erased
 *   before this was written. The device sends all of it, or keeps it to itself.
 */
export type RejectReason =
  'stale' | 'missing_parent' | 'has_newer_child' | 'adjusted' | 'managed_read_only' | 'erased';

export type Outcome =
  | { status: 'applied' }
  | { status: 'unchanged' }
  /** `current` is the row the server holds instead; the device takes it over its own. */
  | { status: 'rejected'; reason: RejectReason; current: StoredRow | null };
