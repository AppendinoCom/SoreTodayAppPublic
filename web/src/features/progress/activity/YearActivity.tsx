import { ChevronLeft, ChevronRight } from 'lucide-react';
import { useMemo, useState } from 'react';
import type { ActivityYear } from '../../../api/types';
import { formatNumber } from '../../../lib/format';
import { Figures } from '../../../stats/Figures';
import { useOpens, type OpensOf } from '../../../stats/opens';
import { useStats } from '../../../stats/useStats';
import { YearMap, type YearDay } from '../../../ui/charts/YearMap';
import { Section } from '../../../ui/Section';
import { ErrorState, Spinner } from '../../../ui/States';
import { t } from '../../../text/text';
import { countOfWeeks } from '../../../text/counts';

type Day = ActivityYear['days'][number];

const shownDay = ({ day, level, workout_ids: ids, sets }: Day, opens: OpensOf): YearDay => ({
  day,
  level,
  rows: [
    { name: t('Workouts'), color: '', value: String(ids.length) },
    { name: t('Work sets'), color: '', value: formatNumber(sets) },
  ],
  opens: opens.day(day, ids),
});

/** The year as a map of days, with the weeks in a row. It has its own year, not the page's period. */
export function YearActivity() {
  const [year, setYear] = useState<number | undefined>(undefined);
  const query = useStats<ActivityYear>('/v1/stats/activity', { year });
  const data = query.data;
  return (
    <Section
      title={t('Year')}
      meta={t('Not tied to the period above')}
      actions={data && <YearSwitch data={data} onYear={setYear} />}
    >
      {query.isError && <ErrorState error={query.error} onRetry={() => void query.refetch()} />}
      {query.isPending && (
        <p className="flex items-center gap-2 py-4 text-sm text-mu">
          <Spinner /> {t('Loading the year…')}
        </p>
      )}
      {data && <Year data={data} />}
    </Section>
  );
}

function YearSwitch({ data, onYear }: { data: ActivityYear; onYear: (year: number) => void }) {
  const at = data.years.indexOf(data.year);
  const older = data.years[at + 1];
  const newer = at > 0 ? data.years[at - 1] : undefined;
  return (
    <>
      <button
        type="button"
        className="btn btn-ghost btn-icon"
        aria-label={t('Year before')}
        disabled={older === undefined}
        onClick={() => older !== undefined && onYear(older)}
      >
        <ChevronLeft size={16} />
      </button>
      <span className="text-[13px] font-medium tabular-nums">{data.year}</span>
      <button
        type="button"
        className="btn btn-ghost btn-icon"
        aria-label={t('Year after')}
        disabled={newer === undefined}
        onClick={() => newer !== undefined && onYear(newer)}
      >
        <ChevronRight size={16} />
      </button>
    </>
  );
}

function Year({ data }: { data: ActivityYear }) {
  const opens = useOpens();
  const days = useMemo(() => data.days.map((entry) => shownDay(entry, opens)), [data.days, opens]);
  return (
    <div className="space-y-5 pt-4">
      <Figures
        items={[
          { key: 'workouts', label: t('Workouts'), value: data.workouts },
          { key: 'days', label: t('Training days'), value: data.training_days },
          { key: 'week', label: t('Workouts a week'), value: formatNumber(data.average_per_week) },
          {
            key: 'run',
            label: t('Current run'),
            value: countOfWeeks(data.current_run),
          },
          {
            key: 'longest',
            label: t('Longest run'),
            value: countOfWeeks(data.longest_run),
          },
        ]}
      />
      <YearMap
        label={t('Workouts of {year}', { year: data.year })}
        year={data.year}
        weekStarts={data.week_starts}
        days={days}
        today={data.today}
      />
    </div>
  );
}
