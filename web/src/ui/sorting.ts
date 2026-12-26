import { useMemo, useState } from 'react';
import type { Column, TableSort } from './DataTable';

type Sortable = number | string | null;

/** Rows by a value, the ones without it last whichever way the order runs. */
export function sortRows<T>(
  rows: readonly T[],
  valueOf: (row: T) => Sortable,
  isDescending: boolean,
): T[] {
  const way = isDescending ? -1 : 1;
  return rows
    .map((row, index) => ({ row, index, value: valueOf(row) }))
    .sort((a, b) => {
      if (a.value === null || b.value === null)
        return Number(a.value === null) - Number(b.value === null) || a.index - b.index;
      const order =
        typeof a.value === 'string' || typeof b.value === 'string'
          ? String(a.value).localeCompare(String(b.value))
          : a.value - b.value;
      return order * way || a.index - b.index;
    })
    .map((entry) => entry.row);
}

/**
 * Keeps which column a table is sorted by. A click on it turns the order round; a new numeric
 * column starts with the largest first, a text one from A.
 */
export function useSorting<T>(
  rows: readonly T[],
  columns: readonly Column<T>[],
  initial: { key: string; isDescending: boolean },
): { rows: T[]; sort: TableSort } {
  const [{ key, isDescending }, setSort] = useState(initial);
  const column = columns.find((entry) => entry.key === key);
  const sorted = useMemo(
    () => (column?.sortBy ? sortRows(rows, column.sortBy, isDescending) : [...rows]),
    [rows, column, isDescending],
  );
  const onSort = (next: string) =>
    setSort((old) =>
      old.key === next
        ? { key: next, isDescending: !old.isDescending }
        : {
            key: next,
            isDescending: columns.find((entry) => entry.key === next)?.numeric ?? false,
          },
    );
  return { rows: sorted, sort: { key, isDescending, onSort } };
}
