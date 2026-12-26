/** A changed row with the number of its change. */
export interface Numbered {
  seq: number;
  /** An erased deletion. */
  erased?: boolean;
  deleted?: boolean;
}

export interface ChangePage<Row extends Numbered> {
  rows: Row[];
  /** Where the next pull starts. */
  cursor: number;
  hasMore: boolean;
}

/**
 * Makes one page of a pull out of what each collection returned. Every list holds the changes of
 * one collection numbered above the device's cursor and up to `head`, lowest first, cut at
 * `limit + 1` (so a full list tells that more is waiting). The page is the `limit` lowest numbers
 * of all of them; whatever does not fit comes with the next pull, and when everything fits the
 * cursor moves to `head`.
 *
 * A device applies a page as one: deletions first, and nothing it already has as the server has it.
 * So a page ends between an erased workout and the first live row after it, which may be one of the
 * same workout, sent anew.
 */
export function pageOfChanges<Row extends Numbered>(
  lists: readonly (readonly Row[])[],
  limit: number,
  head: number,
): ChangePage<Row> {
  const merged = lists.flat().sort((a, b) => a.seq - b.seq);
  const erased = merged.findIndex((row) => row.erased);
  const live = merged.findIndex((row, at) => erased >= 0 && at > erased && !row.deleted);
  const end = live < 0 ? limit : Math.min(limit, live);
  if (merged.length <= end) return { rows: merged, cursor: head, hasMore: false };
  const rows = merged.slice(0, end);
  return { rows, cursor: rows.at(-1)?.seq ?? head, hasMore: true };
}
