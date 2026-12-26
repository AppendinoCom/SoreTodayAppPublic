import { useEffect, useRef, useState, type ReactNode, type RefObject } from 'react';
import { useSearchParams } from 'react-router-dom';
import { formatDay } from '../../lib/format';
import { cn } from '../../ui/cn';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { DataTable, type Column } from '../../ui/DataTable';
import { Section } from '../../ui/Section';
import { useCut } from '../../ui/useCut';
import { RowActions } from './RowActions';
import { ValueDialog } from './ValueDialog';
import { t, tc } from '../../text/text';

export interface LoggedValue {
  id: string;
  day: string;
  value: number;
  /** The mean around it, where the values have one. */
  average?: number;
}

/** How the values of a log are named, written, changed and deleted. */
export interface LogKind {
  /** "Weight", "Waist": the header of the values. */
  name: string;
  /** What one of them is. */
  entry: 'weighIn' | 'measurement';
  /** "kg", "cm", "%". */
  unit: string;
  show: (value: number) => string;
  showChange: (change: number) => string | null;
  /** The value as it is typed, in the shown unit. */
  typedOf: (value: number) => number;
  isValid: (typed: string) => boolean;
  isBusy: boolean;
  onSave: (day: string, typed: number, done: () => void) => void;
  onRemove: (id: string, done: () => void) => void;
}

type Row = LoggedValue & { change: number | null };
type Open = { action: 'edit' | 'remove'; row: Row } | null;

const SHOWN = 14;

const rowsOf = (values: readonly LoggedValue[]): Row[] =>
  values
    .map((value, index) => {
      const before = values[index - 1];
      return { ...value, change: before ? value.value - before.value : null };
    })
    .reverse();

const changeOf = (row: Row, kind: LogKind) =>
  row.change === null ? null : kind.showChange(row.change);

function columnsOf(kind: LogKind, hasAverage: boolean): Column<Row>[] {
  return [
    { key: 'day', header: t('Day'), className: 'font-medium', cell: (row) => formatDay(row.day) },
    { key: 'value', header: kind.name, numeric: true, cell: (row) => kind.show(row.value) },
    {
      key: 'change',
      header: tc('amount', 'Change'),
      numeric: true,
      className: 'text-mu',
      cell: (row) => changeOf(row, kind) ?? '–',
    },
    ...(hasAverage
      ? [
          {
            key: 'average',
            header: t('7-day average'),
            numeric: true,
            className: 'text-mu',
            cell: ({ average }: Row) => (average === undefined ? '–' : kind.show(average)),
          },
        ]
      : []),
  ];
}

/** What the actions of a row do, for a screen reader. */
const actionLabels = (entry: LogKind['entry'], day: string) =>
  entry === 'weighIn'
    ? {
        editLabel: t('Edit the weigh-in of {day}', { day }),
        removeLabel: t('Delete the weigh-in of {day}', { day }),
      }
    : {
        editLabel: t('Edit the measurement of {day}', { day }),
        removeLabel: t('Delete the measurement of {day}', { day }),
      };

/** The value a chart led to: its day is in the address. It is marked and scrolled to. */
function usePickedDay(rows: readonly Row[], list: RefObject<HTMLDivElement | null>) {
  const [params] = useSearchParams();
  const day = params.get('day');
  const index = rows.findIndex((row) => row.day === day);
  const picked = rows[index]?.id;
  useEffect(() => {
    if (picked === undefined) return;
    const marked = list.current?.querySelectorAll<HTMLElement>('[data-selected]') ?? [];
    // One is in the table, one in the phone's list; the hidden one has no box.
    const shown = [...marked].find((row) => row.getClientRects().length > 0);
    shown?.scrollIntoView({ block: 'center' });
  }, [picked, list]);
  return { index, picked };
}

/** The values where a table does not fit. */
function PhoneRows({
  rows,
  picked,
  kind,
  actions,
}: {
  rows: readonly Row[];
  picked: string | undefined;
  kind: LogKind;
  actions: (row: Row) => ReactNode;
}) {
  return (
    <ul className="lg:hidden">
      {rows.map((row) => (
        <li
          key={row.id}
          data-selected={row.id === picked || undefined}
          className={cn(
            'flex items-center justify-between gap-3 border-b border-line py-2 text-sm',
            row.id === picked && 'bg-acl',
          )}
        >
          <span className="tabular-nums">
            <span className="block font-medium">{kind.show(row.value)}</span>
            <span className="text-xs text-mu">
              {[formatDay(row.day), changeOf(row, kind)].filter(Boolean).join(' · ')}
            </span>
          </span>
          {actions(row)}
        </li>
      ))}
    </ul>
  );
}

/** Every value of a log, the latest first; each can be changed or deleted. */
export function LogHistory({
  title,
  meta,
  className,
  values,
  kind,
}: {
  title: string;
  meta: string;
  className?: string | undefined;
  /** Oldest first. */
  values: readonly LoggedValue[];
  kind: LogKind;
}) {
  const [open, setOpen] = useState<Open>(null);
  const list = useRef<HTMLDivElement>(null);
  const all = rowsOf(values);
  const { index, picked } = usePickedDay(all, list);
  const { rows, more } = useCut(all, SHOWN, index);
  if (rows.length === 0) return null;
  const actions = (row: Row) => (
    <RowActions
      {...actionLabels(kind.entry, formatDay(row.day))}
      onEdit={() => setOpen({ action: 'edit', row })}
      onRemove={() => setOpen({ action: 'remove', row })}
    />
  );
  const columns: Column<Row>[] = [
    ...columnsOf(kind, values[0]?.average !== undefined),
    { key: 'actions', header: '', width: 'w-24', className: 'py-1', cell: actions },
  ];
  return (
    <Section title={title} meta={meta} className={className}>
      <div ref={list}>
        <DataTable
          label={title}
          columns={columns}
          rows={rows}
          rowKey={(row) => row.id}
          selectedKey={picked}
        />
        <PhoneRows rows={rows} picked={picked} kind={kind} actions={actions} />
      </div>
      {more}
      <LogDialog open={open} kind={kind} onClose={() => setOpen(null)} />
    </Section>
  );
}

/** Changes the picked value, or asks before it is deleted. */
function LogDialog({ open, kind, onClose }: { open: Open; kind: LogKind; onClose: () => void }) {
  if (open === null) return null;
  const { action, row } = open;
  const day = formatDay(row.day);
  if (action === 'edit')
    return (
      <ValueDialog
        title={t('{measure} of {day}', { measure: kind.name, day })}
        label={`${kind.name} (${kind.unit})`}
        value={String(Math.round(kind.typedOf(row.value) * 100) / 100)}
        isValid={kind.isValid}
        isBusy={kind.isBusy}
        onClose={onClose}
        onSave={(typed) => kind.onSave(row.day, typed, onClose)}
      />
    );
  return (
    <ConfirmDialog
      open
      title={kind.entry === 'weighIn' ? t('Delete weigh-in?') : t('Delete measurement?')}
      body={t('{measure} {value} of {day} is deleted here and in the app.', {
        measure: kind.name,
        value: kind.show(row.value),
        day,
      })}
      confirmLabel={t('Delete')}
      danger
      busy={kind.isBusy}
      onCancel={onClose}
      onConfirm={() => kind.onRemove(row.id, onClose)}
    />
  );
}
