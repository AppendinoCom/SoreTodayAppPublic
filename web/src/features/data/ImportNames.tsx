import { X } from 'lucide-react';
import { useState } from 'react';
import { ExercisePicker } from '../../editor/ExercisePicker';
import { DataTable, type Column } from '../../ui/DataTable';
import { Section } from '../../ui/Section';
import { formatNumber } from '../../lib/format';
import { nameRows, type NameRow } from './importText';
import type { HistoryImport, OpenFile } from './useHistoryImport';
import { countOfSets } from '../../text/counts';
import { t } from '../../text/text';

const becomes = ({ pick, origin, exercise_name }: NameRow): string =>
  pick ? pick.name : origin === 'created' ? t('New exercise of your own') : exercise_name;

interface NamesProps {
  rows: readonly NameRow[];
  disabled: boolean;
  onPick: (row: NameRow) => void;
  onUnpick: (row: NameRow) => void;
}

function RowAction({ row, ...props }: Omit<NamesProps, 'rows'> & { row: NameRow }) {
  const { disabled, onPick, onUnpick } = props;
  if (row.pick) {
    const label =
      row.origin === 'created'
        ? t('Keep as my own exercise')
        : t('Back to {exercise}', { exercise: row.exercise_name });
    return (
      <button
        type="button"
        className="icon-btn"
        title={label}
        aria-label={`${row.name}: ${label}`}
        disabled={disabled}
        onClick={() => onUnpick(row)}
      >
        <X size={16} />
      </button>
    );
  }
  const isNew = row.origin === 'created';
  return (
    <button
      type="button"
      className="btn btn-ghost btn-sm"
      aria-label={t(isNew ? 'Pick the exercise for {name}' : 'Change the exercise for {name}', {
        name: row.name,
      })}
      disabled={disabled}
      onClick={() => onPick(row)}
    >
      {isNew ? t('Pick') : t('Change')}
    </button>
  );
}

function NamesTable({ label, rows, ...actions }: NamesProps & { label: string }) {
  const columns: Column<NameRow>[] = [
    {
      key: 'name',
      header: t('In the file'),
      width: 'w-[38%]',
      cell: ({ name }) => <span className="block truncate font-medium">{name}</span>,
    },
    {
      key: 'sets',
      header: t('Sets'),
      numeric: true,
      width: 'w-20',
      cell: ({ set_count }) => formatNumber(set_count, 0),
    },
    {
      key: 'becomes',
      header: t('Comes in as'),
      cell: (row) => (
        <span className={row.pick || row.origin !== 'created' ? 'block truncate' : 'text-mu'}>
          {becomes(row)}
        </span>
      ),
    },
    {
      key: 'action',
      header: '',
      width: 'w-24',
      cell: (row) => (
        <span className="flex justify-end">
          <RowAction row={row} {...actions} />
        </span>
      ),
    },
  ];
  return (
    <DataTable label={label} columns={columns} rows={rows} rowKey={({ name }) => name} isFixed />
  );
}

/** The same rows on a phone: the name over its sets and what it becomes. */
function NamesList({ rows, ...actions }: NamesProps) {
  return (
    <ul className="lg:hidden">
      {rows.map((row) => (
        <li
          key={row.name}
          className="flex items-center gap-3 border-b border-divider py-2.5 last:border-b-0"
        >
          <span className="min-w-0 flex-1">
            <span className="block text-[15px] font-medium">{row.name}</span>
            <span className="block text-[13px] text-mu">
              {countOfSets(row.set_count)} · {becomes(row)}
            </span>
          </span>
          <RowAction row={row} {...actions} />
        </li>
      ))}
    </ul>
  );
}

/** Every exercise of the file and what it comes in as; the lifter may point each at another one. */
export function ImportNames({ open, pick }: { open: OpenFile; pick: HistoryImport['pick'] }) {
  const [asked, setAsked] = useState<NameRow | null>(null);
  const { missing, found } = nameRows(open.preview.names, open.picks);
  const props = {
    disabled: open.isSaving,
    onPick: setAsked,
    onUnpick: (row: NameRow) => pick(row.name, null),
  };
  return (
    <>
      {missing.length > 0 && (
        <Section title={t('Not found in the library')} meta={String(missing.length)}>
          <p className="py-2.5 text-[13px] text-mu">
            {t(
              'Each becomes an exercise of your own. Where you know which exercise it is, pick it instead.',
            )}
          </p>
          <NamesTable label={t('Not found in the library')} rows={missing} {...props} />
          <NamesList rows={missing} {...props} />
        </Section>
      )}
      {found.length > 0 && (
        <Section title={t('Found')} meta={String(found.length)}>
          <NamesTable label={t('Found')} rows={found} {...props} />
          <NamesList rows={found} {...props} />
        </Section>
      )}
      <ExercisePicker
        open={asked !== null}
        title={asked ? t('Which exercise is {name}?', { name: asked.name }) : undefined}
        onClose={() => setAsked(null)}
        onPick={(exercise) => {
          if (asked) pick(asked.name, { id: exercise.id, name: exercise.name });
          setAsked(null);
        }}
      />
    </>
  );
}
