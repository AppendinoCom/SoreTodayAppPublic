import { ArrowDown, ArrowUp } from 'lucide-react';
import type { HTMLAttributes, ReactNode } from 'react';
import { Link } from 'react-router-dom';
import { cn } from './cn';

/**
 * The desktop form of a long list (docs/DESIGN_STANDARDS.md §3): one dense table on the page with
 * hairlines between its rows, instead of a column of phone cards. Text reads left, numbers right
 * in tabular figures. A row with an `href` opens as a whole, through the link in its first cell,
 * so it works with the keyboard too; `onRowSelect` does the same with a button, for a row that
 * opens a dialog or picks a day. Below `lg` the page shows its phone cards instead; the table is
 * hidden there.
 */
export interface Column<T> {
  key: string;
  header: string;
  /** Numbers align right. */
  numeric?: boolean;
  /** Width classes for the header and the cells, e.g. `w-24`. */
  width?: string;
  /** Extra classes for the body cells only (colour, wrapping). */
  className?: string;
  cell: (row: T) => ReactNode;
  /** What the column sorts by; without it the header is plain text. */
  sortBy?: (row: T) => number | string | null;
}

/** The column the rows are in the order of; `ui/sorting.ts` keeps it and sorts. */
export interface TableSort {
  key: string;
  isDescending: boolean;
  onSort: (key: string) => void;
}

interface DataTableProps<T> {
  label: string;
  columns: readonly Column<T>[];
  rows: readonly T[];
  rowKey: (row: T) => string;
  rowHref?: (row: T) => string;
  onRowSelect?: (row: T) => void;
  /** The selected row, shown in the accent tint. */
  selectedKey?: string | undefined;
  /** The row marked as if the pointer were on it: what a picture beside the table points at. */
  pointedKey?: string | null | undefined;
  /** The row the pointer or the keyboard is on; null once it leaves. */
  onRowPoint?: (row: T | null) => void;
  sort?: TableSort | undefined;
  /** A narrow cell before the first column, such as the grip a row is dragged by. */
  lead?: ((row: T) => ReactNode) | undefined;
  /** What else goes on the row, such as what may be dropped on it. */
  rowProps?: ((row: T) => HTMLAttributes<HTMLTableRowElement>) | undefined;
  /** Every column as wide as its `width` says; those without one share the rest. */
  isFixed?: boolean;
  className?: string;
}

export function DataTable<T>({
  label,
  columns,
  rows,
  rowKey,
  rowHref,
  onRowSelect,
  selectedKey,
  pointedKey,
  onRowPoint,
  sort,
  lead,
  rowProps,
  isFixed = false,
  className,
}: DataTableProps<T>) {
  return (
    <div className={cn('hidden overflow-x-auto lg:block', className)}>
      <table
        className={cn('w-full border-collapse text-[13.5px]', isFixed && 'table-fixed')}
        aria-label={label}
      >
        <TableHead columns={columns} sort={sort} hasLead={lead !== undefined} />
        <tbody>
          {rows.map((row) => (
            <DataRow
              key={rowKey(row)}
              row={row}
              columns={columns}
              href={rowHref?.(row)}
              onSelect={onRowSelect && (() => onRowSelect(row))}
              selected={selectedKey !== undefined && rowKey(row) === selectedKey}
              pointed={rowKey(row) === pointedKey}
              lead={lead}
              more={rowProps?.(row)}
              onPoint={onRowPoint && ((isOn) => onRowPoint(isOn ? row : null))}
            />
          ))}
        </tbody>
      </table>
    </div>
  );
}

function TableHead<T>({
  columns,
  sort,
  hasLead,
}: {
  columns: readonly Column<T>[];
  sort: TableSort | undefined;
  hasLead: boolean;
}) {
  return (
    <thead>
      <tr className="border-b border-line">
        {hasLead && <th className="w-6 p-0" aria-hidden />}
        {columns.map((column) => (
          <th
            key={column.key}
            scope="col"
            aria-sort={ariaSort(column.key, sort)}
            className={cn(
              'whitespace-nowrap py-2 pr-4 text-th text-mu last:pr-0',
              column.numeric ? 'text-right' : 'text-left',
              column.width,
            )}
          >
            {sort && column.sortBy ? (
              <SortHeader name={column.header} id={column.key} sort={sort} />
            ) : (
              column.header
            )}
          </th>
        ))}
      </tr>
    </thead>
  );
}

function ariaSort(key: string, sort: TableSort | undefined) {
  if (sort?.key !== key) return undefined;
  return sort.isDescending ? 'descending' : 'ascending';
}

function SortHeader({ name, id, sort }: { name: string; id: string; sort: TableSort }) {
  const isActive = sort.key === id;
  const Arrow = sort.isDescending ? ArrowDown : ArrowUp;
  return (
    <button
      type="button"
      className={cn('inline-flex items-center gap-1 hover:text-tx', isActive && 'text-tx')}
      onClick={() => sort.onSort(id)}
    >
      {name}
      {isActive && <Arrow size={12} aria-hidden />}
    </button>
  );
}

const COVER =
  "text-left outline-none after:absolute after:inset-0 after:content-[''] focus-visible:after:outline focus-visible:after:outline-2 focus-visible:after:-outline-offset-2 focus-visible:after:outline-ac";

function RowOpener({
  href,
  onSelect,
  selected,
  children,
}: {
  href: string | undefined;
  onSelect: (() => void) | undefined;
  selected: boolean;
  children: ReactNode;
}) {
  if (href) {
    return (
      <Link to={href} className={COVER}>
        {children}
      </Link>
    );
  }
  return (
    <button type="button" className={COVER} aria-pressed={selected} onClick={onSelect}>
      {children}
    </button>
  );
}

function DataRow<T>({
  row,
  columns,
  href,
  onSelect,
  selected,
  pointed,
  lead,
  more,
  onPoint,
}: {
  row: T;
  columns: readonly Column<T>[];
  href: string | undefined;
  onSelect: (() => void) | undefined;
  selected: boolean;
  pointed: boolean;
  lead: ((row: T) => ReactNode) | undefined;
  more: HTMLAttributes<HTMLTableRowElement> | undefined;
  onPoint: ((isOn: boolean) => void) | undefined;
}) {
  const opens = Boolean(href || onSelect);
  const point = (isOn: boolean) => onPoint && (() => onPoint(isOn));
  return (
    <tr
      {...more}
      data-selected={selected || undefined}
      {...{ onPointerEnter: point(true), onPointerLeave: point(false) }}
      {...{ onFocus: point(true), onBlur: point(false) }}
      className={cn(
        'border-b border-line',
        opens && 'relative hover:bg-hover',
        pointed && 'bg-hover',
        selected && 'bg-acl hover:bg-acl',
        more?.className,
      )}
    >
      {lead && <td className="relative z-[1] w-6 p-0 align-middle">{lead(row)}</td>}
      {columns.map((column, index) => (
        <td
          key={column.key}
          className={cn(
            'py-2.5 pr-4 align-middle last:pr-0',
            column.numeric && 'text-right tabular-nums',
            column.width,
            column.className,
          )}
        >
          {opens && index === 0 ? (
            <RowOpener href={href} onSelect={onSelect} selected={selected}>
              {column.cell(row)}
            </RowOpener>
          ) : (
            column.cell(row)
          )}
        </td>
      ))}
    </tr>
  );
}
