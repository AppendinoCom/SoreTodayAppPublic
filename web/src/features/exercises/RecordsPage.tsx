import { muscleWord } from '../../catalog/shownWords';
import { Trophy } from 'lucide-react';
import { useMemo, useState } from 'react';
import type { RecordEvents, StatsPeriod } from '../../api/types';
import { formatNumber } from '../../lib/format';
import { useBackToProgress } from '../../stats/BackToProgress';
import { Figures, type Figure } from '../../stats/Figures';
import { isComparable, periodQuery } from '../../stats/period';
import {
  ANY_RECORD,
  countRecords,
  filterRecords,
  groupRecords,
  type RecordFilter,
} from '../../stats/recordGroups';
import { StatsBar } from '../../stats/StatsBar';
import { usePeriod, useStats } from '../../stats/useStats';
import { percentChange, RECORD_KINDS, shareChange } from '../../stats/words';
import { SelectField } from '../../ui/Fields';
import { PageColumns } from '../../ui/PageColumns';
import { EmptyState, ErrorState, PageHeader, PageLoader } from '../../ui/States';
import { AllTimeBests } from './records/AllTimeBests';
import { RecordCounts } from './records/RecordCounts';
import { RecordTimeline } from './records/RecordTimeline';
import { t, tc } from '../../text/text';

/** Every record of a period as a timeline, and the bests of every exercise. */
export function RecordsPage() {
  const { period } = usePeriod();
  const query = useStats<RecordEvents>('/v1/stats/record-events', periodQuery(period));
  return (
    <>
      <PageHeader title={t('Records')} back={useBackToProgress()} />
      <StatsBar dates={query.data?.period} isLoading={query.isPlaceholderData} />
      {query.isPending ? (
        <PageLoader label={t('Loading records…')} />
      ) : query.isError ? (
        <ErrorState error={query.error} onRetry={() => void query.refetch()} />
      ) : (
        <div className="space-y-8 lg:space-y-10">
          {query.data.events.length === 0 ? (
            <EmptyState
              icon={<Trophy />}
              title={t('No records in this period')}
              body={t('A record is a value that beats an earlier one of the same exercise.')}
            />
          ) : (
            <PeriodRecords data={query.data} />
          )}
          <AllTimeBests />
        </div>
      )}
    </>
  );
}

function figuresOf({ events, before, period }: RecordEvents): Figure[] {
  const exercises = countRecords(events, (event) => [event.exercise_id]);
  const names = new Map(events.map((event) => [event.exercise_id, event.exercise_name]));
  const most = exercises[0];
  return [
    {
      key: 'records',
      label: t('Records'),
      value: formatNumber(events.length, 0),
      detail: beforeText(events.length, before, period),
    },
    { key: 'exercises', label: t('Exercises with a record'), value: exercises.length },
    {
      key: 'workouts',
      label: t('Workouts with a record'),
      value: new Set(events.map((event) => event.workout_id)).size,
    },
    ...(most
      ? [
          {
            key: 'most',
            label: t('Most records'),
            value: most.count,
            detail: names.get(most.key) ?? most.key,
          },
        ]
      : []),
  ];
}

function beforeText(now: number, before: number | null, period: StatsPeriod) {
  if (before === null) return undefined;
  const change = isComparable(period) ? shareChange(now, before) : null;
  const was = formatNumber(before, 0);
  return change === null
    ? t('before {before}', { before: was })
    : t('{change} · before {before}', { change: percentChange(change), before: was });
}

function PeriodRecords({ data }: { data: RecordEvents }) {
  const [filter, setFilter] = useState(ANY_RECORD);
  const change = (next: Partial<RecordFilter>) => setFilter((old) => ({ ...old, ...next }));
  const groups = useMemo(
    () => groupRecords(filterRecords(data.events, filter)),
    [data.events, filter],
  );
  return (
    <>
      <Figures items={figuresOf(data)} />
      <PageColumns
        main={
          <RecordTimeline
            key={`${data.period.from}${filter.kind}${filter.muscle}`}
            groups={groups}
            filters={<RecordFilters data={data} filter={filter} onChange={change} />}
          />
        }
        aside={<RecordCounts events={data.events} filter={filter} onChange={change} />}
      />
    </>
  );
}

function RecordFilters({
  data,
  filter,
  onChange,
}: {
  data: RecordEvents;
  filter: RecordFilter;
  onChange: (change: Partial<RecordFilter>) => void;
}) {
  const kinds = new Set(data.events.map((event) => event.kind));
  const muscles = [...new Set(data.events.flatMap((event) => event.muscles))].sort();
  return (
    <div className="grid grid-cols-2 gap-3 py-3 sm:max-w-md">
      <SelectField
        label={tc('sort', 'Kind')}
        value={filter.kind}
        options={[
          { value: '', label: t('Any kind') },
          ...RECORD_KINDS.filter(({ kind }) => kinds.has(kind)).map(({ kind, label }) => ({
            value: kind,
            label,
          })),
        ]}
        onChange={(event) => onChange({ kind: event.target.value as RecordFilter['kind'] })}
      />
      <SelectField
        label={t('Muscle')}
        value={filter.muscle}
        options={[
          { value: '', label: t('Any muscle') },
          ...muscles.map((muscle) => ({ value: muscle, label: muscleWord(muscle) })),
        ]}
        onChange={(event) => onChange({ muscle: event.target.value })}
      />
    </div>
  );
}
