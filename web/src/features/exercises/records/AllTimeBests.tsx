import { ChevronRight, Search } from 'lucide-react';
import { useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import type { RecordsSummary } from '../../../api/types';
import { nameMatcher } from '../../../catalog/exerciseIndex';
import { formatClock, formatDay, formatNumber } from '../../../lib/format';
import { formatWeightOf } from '../../../prefs/appPrefs';
import { dayOf } from '../../../stats/moment';
import { usePeriod, useStats, useUnits } from '../../../stats/useStats';
import { distanceText, paceText, type Units } from '../../../stats/words';
import { DataTable, type Column } from '../../../ui/DataTable';
import { Section } from '../../../ui/Section';
import { useSorting } from '../../../ui/sorting';
import { ErrorState, Spinner } from '../../../ui/States';
import { t } from '../../../text/text';

type Bests = RecordsSummary['exercises'][number];

/** Columns the table has no room for while the window is narrow. */
const WIDE = 'hidden wide:table-cell';

const FIRST_ROWS = 20;

const nameOf = (bests: Bests) => bests.name ?? bests.exerciseId;
const hrefOf = (bests: Bests) => `/progress/exercises/${encodeURIComponent(bests.exerciseId)}`;

/** The bests of every exercise over the whole log. */
export function AllTimeBests() {
  const query = useStats<RecordsSummary>('/v1/stats/records');
  if (query.isError) return <ErrorState error={query.error} onRetry={() => void query.refetch()} />;
  if (query.isPending)
    return (
      <p className="flex items-center gap-2 text-sm text-mu">
        <Spinner /> {t('Loading the bests of every exercise…')}
      </p>
    );
  if (query.data.exercises.length === 0) return null;
  return <Bests all={query.data.exercises} />;
}

const RecordSearch = ({
  query,
  onChange,
}: {
  query: string;
  onChange: (query: string) => void;
}) => (
  <label className="relative block max-w-md py-3">
    <span className="sr-only">{t('Search records')}</span>
    <Search
      size={16}
      className="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 text-li"
    />
    <input
      className="field pl-9"
      placeholder={t('Search by exercise')}
      value={query}
      onChange={(event) => onChange(event.target.value)}
    />
  </label>
);

function Bests({ all }: { all: readonly Bests[] }) {
  const units = useUnits();
  const { link } = usePeriod();
  const [query, setQuery] = useState('');
  const columns = useMemo(() => bestColumns(units, all), [units, all]);
  const { rows, sort } = useSorting(all, columns, { key: 'date', isDescending: true });
  const [showsAll, setShowsAll] = useState(false);
  const matches = nameMatcher(query);
  const found = rows.filter((bests) => matches(nameOf(bests)));
  const shown = showsAll ? found : found.slice(0, FIRST_ROWS);
  return (
    <Section title={t('All-time bests')} meta={t('Not tied to the period above')}>
      <RecordSearch query={query} onChange={setQuery} />
      {shown.length === 0 ? (
        <p className="text-sm text-mu">
          {t('No exercise matches “{query}”.', { query: query.trim() })}
        </p>
      ) : (
        <>
          <DataTable
            label={t('All-time bests')}
            columns={columns}
            rows={shown}
            rowKey={(bests) => bests.exerciseId}
            rowHref={(bests) => link(hrefOf(bests))}
            sort={sort}
          />
          <ul className="divide-y divide-line border-t border-line lg:hidden">
            {shown.map((bests) => (
              <BestRow
                key={bests.exerciseId}
                bests={bests}
                units={units}
                to={link(hrefOf(bests))}
              />
            ))}
          </ul>
          {shown.length < found.length && (
            <button
              type="button"
              className="btn btn-secondary mt-4"
              onClick={() => setShowsAll(true)}
            >
              {t(
                '{count, plural, one{Show all {count} exercise} other{Show all {count} exercises}}',
                { count: found.length },
              )}
            </button>
          )}
        </>
      )}
    </Section>
  );
}

/** A kind of record nobody has, such as a pace without cardio, takes no column. */
function bestColumns(units: Units, all: readonly Bests[]): Column<Bests>[] {
  type Kind = keyof Bests['records'];
  const best = (
    key: Kind,
    header: string,
    text: (value: number) => string,
    width = '',
  ): Column<Bests> => ({
    key,
    header,
    numeric: true,
    width,
    className: 'whitespace-nowrap',
    sortBy: ({ records }) => records[key]?.value ?? null,
    cell: ({ records }) => {
      const value = records[key]?.value;
      return value === undefined ? <span className="text-mu">–</span> : text(value);
    },
  });
  const weight = (value: number) => formatWeightOf(value, units.weight);
  const bests = [
    best('heaviestWeight', t('Heaviest'), weight),
    best('bestOneRepMax', t('Est. 1RM'), weight),
    best('mostReps', t('Most reps'), (value) => formatNumber(value, 0)),
    best(
      'bestSessionVolume',
      t('Best volume'),
      (value) => formatWeightOf(value, units.weight, 0),
      WIDE,
    ),
    best('longestMeters', t('Farthest'), (value) => distanceText(value, units.distance)),
    best('longestSeconds', t('Longest time'), formatClock, WIDE),
    best('fastestPace', t('Best pace'), (value) => paceText(value, units.distance)),
  ].filter(({ key }) => all.some(({ records }) => records[key as Kind] !== null));
  return [
    {
      key: 'exercise',
      header: t('Exercise'),
      className: 'max-w-0 w-[30%] truncate font-medium',
      sortBy: nameOf,
      cell: nameOf,
    },
    ...bests,
    {
      key: 'date',
      header: t('Newest'),
      numeric: true,
      className: 'whitespace-nowrap text-mu',
      sortBy: (bests) => bests.latestRecordAt,
      cell: (bests) => formatDay(dayOf(bests.latestRecordAt)),
    },
  ];
}

/** The app's row of a record, below `lg`. */
function BestRow({ bests, units, to }: { bests: Bests; units: Units; to: string }) {
  const { heaviestWeight, bestOneRepMax, mostReps, longestMeters, longestSeconds, fastestPace } =
    bests.records;
  const isCardio = longestMeters !== null || fastestPace !== null;
  const facts = [
    heaviestWeight &&
      t('Heaviest {weight}', { weight: formatWeightOf(heaviestWeight.value, units.weight) }),
    bestOneRepMax &&
      t('Est. 1RM {weight}', { weight: formatWeightOf(bestOneRepMax.value, units.weight) }),
    !heaviestWeight && mostReps && t('Most reps {reps}', { reps: mostReps.value }),
    longestMeters &&
      t('Farthest {distance}', { distance: distanceText(longestMeters.value, units.distance) }),
    isCardio &&
      longestSeconds &&
      t('Longest time {clock}', { clock: formatClock(longestSeconds.value) }),
    fastestPace && t('Best pace {pace}', { pace: paceText(fastestPace.value, units.distance) }),
  ].filter(Boolean);
  return (
    <li>
      <Link to={to} className="flex items-center gap-3 py-2.5 text-sm">
        <span className="min-w-0 flex-1">
          <span className="block truncate font-medium">{nameOf(bests)}</span>
          <span className="flex flex-wrap gap-x-2 text-xs tabular-nums text-mu">
            {facts.map((fact) => (
              <span key={String(fact)} className="whitespace-nowrap">
                {fact}
              </span>
            ))}
          </span>
        </span>
        <span className="shrink-0 text-xs text-mu">{formatDay(dayOf(bests.latestRecordAt))}</span>
        <ChevronRight size={16} className="shrink-0 text-li" />
      </Link>
    </li>
  );
}
