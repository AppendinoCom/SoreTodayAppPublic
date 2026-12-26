import type { Collection } from '../engine/sync/collections.js';
import { parseInstant, type Instant } from '../engine/sync/instant.js';
import { jsonEqual } from '../engine/sync/json-equal.js';
import type { StoredRow } from '../engine/sync/rows.js';
import { dataColumns, ROW_DATA, type RowDataOf } from './rows.js';

/** A row as read from the database, with the number of its last change. */
export interface DecodedRow<C extends Collection = Collection> extends StoredRow {
  collection: C;
  seq: number;
  data: RowDataOf<C>;
}

/** A moment as the database gives it. */
export function instantOf(value: unknown, column: string): Instant {
  const instant = typeof value === 'string' ? parseInstant(value) : null;
  if (instant === null) throw new Error(`Column ${column} is not a moment: ${String(value)}`);
  return instant;
}

/** A deleted row's data never leaves the server and may have been erased, so it may be anything. */
function dataOf<C extends Collection>(
  collection: C,
  fields: Record<string, unknown>,
  deleted: boolean,
): RowDataOf<C> {
  const schema = ROW_DATA[collection];
  const read = deleted ? schema.safeParse(fields) : { data: schema.parse(fields) };
  return (read.data ?? fields) as RowDataOf<C>;
}

const isSet = (value: unknown): boolean => value !== null && value !== undefined;

/**
 * Whether the content of a deleted row that others hang under is gone for good. A workout says when
 * it was erased; of a program an empty document says so, as no program is without one.
 */
function isErased(collection: Collection, record: Record<string, unknown>): boolean {
  if (collection === 'programs') return jsonEqual(record['document'], {});
  return isSet(record['erased_at']) && record['erased_at'] === record['deleted_at'];
}

/**
 * Turns a database row of a collection into the row the sync rules and the endpoints work with.
 * The data passes its schema, so what leaves the server has the same shape as what may enter it.
 */
export function decodeRow<C extends Collection>(
  collection: C,
  record: Record<string, unknown>,
): DecodedRow<C> {
  const fields: Record<string, unknown> = {};
  for (const column of dataColumns(collection)) fields[column] = record[column];
  const deleted = isSet(record['deleted_at']);
  const data = dataOf(collection, fields, deleted);
  return {
    collection,
    id: String(record['id']),
    updatedAt: instantOf(record['updated_at'], 'updated_at'),
    deleted,
    ...(deleted && isErased(collection, record) && { erased: true }),
    seq: Number(record['seq']),
    data,
  };
}
