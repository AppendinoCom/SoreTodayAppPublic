import { muscleWord } from '../../../catalog/shownWords';
import { ChevronRight } from 'lucide-react';
import { useMemo } from 'react';
import { Link } from 'react-router-dom';
import type { MuscleRow, StatsPeriod } from '../../../api/types';
import { StateWord } from '../../../figure/MuscleFigure';
import type { FigureView } from '../../../figure/viewParts';
import { stateRank, stateText, viewTip } from '../../../figure/views';
import { formatNumber } from '../../../lib/format';
import { Change } from '../../../stats/Figures';
import { useOpens, type OpensOf } from '../../../stats/opens';
import { isComparable } from '../../../stats/period';
import { amountChange } from '../../../stats/words';
import { RangeBar } from '../../../ui/charts/Small';
import { DataTable, type Column } from '../../../ui/DataTable';
import { useSorting } from '../../../ui/sorting';
import { rich } from '../../../text/rich';
import { t } from '../../../text/text';

/** The end of the bars while no muscle goes over it. */
const LEAST_SCALE = 20;

interface Scale {
  top: number;
  /** Whether the period before is as long, so that its bar may stand beside this one. */
  compares: boolean;
  /** The view that says how the sets stand against the range. */
  sets: FigureView;
  opens: OpensOf;
}

function SetsBar({
  entry,
  scale,
  className,
}: {
  entry: MuscleRow;
  scale: Scale;
  className?: string;
}) {
  const { range } = entry;
  return (
    <RangeBar
      value={entry.now.sets_per_week}
      before={scale.compares ? entry.before?.sets_per_week : null}
      range={range ? [range[0] ?? 0, range[1] ?? 0] : undefined}
      top={scale.top}
      tip={viewTip(scale.sets, entry, scale.opens.muscle(entry.muscle))}
      {...(className === undefined ? {} : { className })}
    />
  );
}

/** The sets, against the range and the period before. */
function setColumns(scale: Scale): Column<MuscleRow>[] {
  const { compares } = scale;
  return [
    {
      key: 'muscle',
      header: t('Muscle'),
      width: 'w-28',
      className: 'whitespace-nowrap font-medium',
      sortBy: (entry) => muscleWord(entry.muscle),
      cell: (entry) => muscleWord(entry.muscle),
    },
    {
      key: 'bar',
      header: '',
      className: 'min-w-24',
      cell: (entry) => <SetsBar entry={entry} scale={scale} />,
    },
    {
      key: 'sets',
      header: t('Sets a week'),
      numeric: true,
      className: 'font-medium',
      sortBy: (entry) => entry.now.sets_per_week,
      cell: (entry) => formatNumber(entry.now.sets_per_week),
    },
    {
      key: 'change',
      header: t('Before'),
      numeric: true,
      width: 'hidden wide:table-cell',
      sortBy: (entry) =>
        entry.before ? entry.now.sets_per_week - entry.before.sets_per_week : null,
      cell: (entry) =>
        entry.before && (
          <Change>
            {compares
              ? amountChange(entry.now.sets_per_week - entry.before.sets_per_week)
              : formatNumber(entry.before.sets_per_week)}
          </Change>
        ),
    },
    {
      key: 'days',
      header: t('Times a week'),
      numeric: true,
      width: 'hidden wide:table-cell',
      sortBy: (entry) => entry.now.days_per_week,
      cell: (entry) => formatNumber(entry.now.days_per_week),
    },
  ];
}

function Reason({ view, entry }: { view: FigureView; entry: MuscleRow }) {
  const reason = view.reasonOf?.(entry);
  return reason ? <span className="block text-xs text-mu">{reason}</span> : null;
}

/** What the figure shows, in words. */
const stateColumn = (view: FigureView): Column<MuscleRow> => ({
  key: 'state',
  header: view.label,
  width: 'pl-3',
  sortBy: (entry) => stateRank(view, entry),
  cell: (entry) => (
    // As wide as "Far below the range"; only what is longer takes a second line.
    <span className="block min-w-[8.75rem]">
      <StateWord color={view.stateOf(entry).color}>{stateText(view, entry)}</StateWord>
      <Reason view={view} entry={entry} />
    </span>
  ),
});

interface MuscleTableProps {
  muscles: readonly MuscleRow[];
  period: StatsPeriod;
  /** What the figure beside it shows. */
  view: FigureView;
  sets: FigureView;
  /** The muscle the pointer is on, here or on the figure. */
  pointed: string | null;
  onPoint: (muscle: string | null) => void;
}

export function MuscleTable(props: MuscleTableProps) {
  const { muscles, period, view, sets, pointed, onPoint } = props;
  const opens = useOpens();
  const top = Math.max(LEAST_SCALE, ...muscles.map((entry) => entry.now.sets_per_week));
  const hasBefore = period.before !== null;
  const compares = isComparable(period);
  const scale = useMemo(() => ({ top, compares, sets, opens }), [top, compares, sets, opens]);
  const columns = useMemo(
    () => [
      ...setColumns(scale).filter((column) => hasBefore || column.key !== 'change'),
      stateColumn(view),
    ],
    [scale, hasBefore, view],
  );
  const { rows, sort } = useSorting(muscles, columns, { key: 'sets', isDescending: true });
  const pathOf = (entry: MuscleRow) => opens.muscle(entry.muscle).to;
  return (
    <div className="min-w-0">
      <DataTable
        label={t('Muscles')}
        columns={columns}
        rows={rows}
        rowKey={(entry) => entry.muscle}
        rowHref={pathOf}
        sort={sort}
        pointedKey={pointed}
        onRowPoint={(entry) => onPoint(entry?.muscle ?? null)}
      />
      <ul className="lg:hidden">
        {rows.map((entry) => (
          <MuscleLine
            key={entry.muscle}
            entry={entry}
            scale={scale}
            view={view}
            to={pathOf(entry)}
          />
        ))}
      </ul>
      <p className="mt-2 text-xs text-mu">
        {t('Shaded: the range of your goal and level.')}
        {compares && ` ${t('The tick is the period before.')}`}
      </p>
    </div>
  );
}

/** A muscle below `lg`. */
function MuscleLine({
  entry,
  scale,
  view,
  to,
}: {
  entry: MuscleRow;
  scale: Scale;
  view: FigureView;
  to: string;
}) {
  const { now } = entry;
  return (
    <li className="border-b border-line">
      <Link to={to} className="flex items-center gap-3 py-2.5 hover:bg-hover">
        <span className="min-w-0 flex-1">
          <span className="flex items-baseline justify-between gap-3 text-sm">
            <span className="truncate font-medium">{muscleWord(entry.muscle)}</span>
            <span className="shrink-0 tabular-nums">
              {rich(
                '{count, plural, one{{sets} <q>set · {days}×</q>} other{{sets} <q>sets · {days}×</q>}}',
                { q: (text) => <span className="text-xs text-mu">{text}</span> },
                {
                  count: now.sets_per_week,
                  sets: formatNumber(now.sets_per_week),
                  days: formatNumber(now.days_per_week),
                },
              )}
            </span>
          </span>
          <SetsBar entry={entry} scale={scale} className="my-1" />
          <StateWord color={view.stateOf(entry).color}>{stateText(view, entry)}</StateWord>
          <Reason view={view} entry={entry} />
        </span>
        <ChevronRight size={16} className="shrink-0 text-li" aria-hidden />
      </Link>
    </li>
  );
}
