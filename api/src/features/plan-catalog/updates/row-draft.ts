import { deletedRow, liveRow } from '../../../db/row-writer.js';
import { COLLECTIONS, type Collection } from '../../../engine/sync/collections.js';
import type { Instant } from '../../../engine/sync/instant.js';
import { jsonEqual } from '../../../engine/sync/json-equal.js';
import type { IncomingRow, RowData } from '../../../engine/sync/rows.js';
import type { DecodedRow } from '../../../model/decode.js';
import { ROW_DATA, type RowDataOf } from '../../../model/rows.js';

interface Entry {
  collection: Collection;
  id: string;
  stored: DecodedRow | null;
  /** What it is now; null once it is gone. */
  data: unknown;
}

/** Stored rows and what a chain of changes makes of them, before any of it is written. */
export interface RowDraft {
  /** The rows of a collection as they are by now, without those that are gone. */
  all<C extends Collection>(collection: C): [id: string, data: RowDataOf<C>][];
  get<C extends Collection>(collection: C, id: string): RowDataOf<C> | null;
  put<C extends Collection>(collection: C, id: string, data: RowDataOf<C>): void;
  /** Changes some fields of a row that is there. */
  change(collection: Collection, id: string, fields: Record<string, unknown>): void;
  remove(collection: Collection, id: string): void;
  /** The rows that are not what is stored, written at `at`; parents before children. */
  changed(at: Instant): IncomingRow[];
  /** When the rows that change were last written. */
  moments(): Instant[];
}

export function createRowDraft(stored: readonly DecodedRow[]): RowDraft {
  const keyOf = (collection: Collection, id: string) => `${collection}/${id}`;
  const entries = new Map<string, Entry>(
    stored.map((row) => [
      keyOf(row.collection, row.id),
      { collection: row.collection, id: row.id, stored: row, data: row.data },
    ]),
  );
  const put = (collection: Collection, id: string, data: unknown): void => {
    const key = keyOf(collection, id);
    entries.set(key, { collection, id, stored: entries.get(key)?.stored ?? null, data });
  };
  const get = (collection: Collection, id: string): unknown =>
    entries.get(keyOf(collection, id))?.data ?? null;
  const differing = () =>
    COLLECTIONS.flatMap((collection) =>
      [...entries.values()].filter(
        (entry) =>
          entry.collection === collection &&
          !jsonEqual(entry.data ?? null, entry.stored?.data ?? null),
      ),
    );
  return {
    all: <C extends Collection>(collection: C) =>
      [...entries.values()].flatMap((entry): [string, RowDataOf<C>][] =>
        entry.collection === collection && entry.data !== null
          ? [[entry.id, entry.data as RowDataOf<C>]]
          : [],
      ),
    get: <C extends Collection>(collection: C, id: string) =>
      get(collection, id) as RowDataOf<C> | null,
    put,
    change: (collection, id, fields) => {
      const data = get(collection, id);
      if (data !== null) put(collection, id, { ...(data as RowData), ...fields });
    },
    remove: (collection, id) => put(collection, id, null),
    changed: (at) =>
      differing().map(({ collection, id, data }) =>
        data === null
          ? deletedRow(collection, id, at)
          : liveRow(collection, id, at, ROW_DATA[collection].parse(data) as RowData),
      ),
    moments: () => differing().flatMap(({ stored: row }) => row?.updatedAt ?? []),
  };
}
