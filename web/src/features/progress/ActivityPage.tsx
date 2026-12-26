import type { TrainingOverTime } from '../../api/types';
import { useState } from 'react';
import { isMonthly, periodQuery } from '../../stats/period';
import { MetricChart, MetricTabs } from '../../stats/MetricChart';
import type { Metric } from '../../stats/metrics';
import { useBackToProgress } from '../../stats/BackToProgress';
import { StatsBar } from '../../stats/StatsBar';
import { usePeriod, useStats } from '../../stats/useStats';
import { Segmented } from '../../ui/Segmented';
import { ErrorState, PageHeader, PageLoader } from '../../ui/States';
import { ProgramWeeks } from './activity/ProgramWeeks';
import { TrainingTimes } from './activity/TrainingTimes';
import { YearActivity } from './activity/YearActivity';
import { t } from '../../text/text';

const METRICS: readonly Metric[] = [
  'workouts',
  'seconds',
  'median_seconds',
  'sets',
  'volume',
  'records',
  'adherence',
];

/** When and how much the lifter trains: over time, over the year, by day and hour, by plan. */
export function ActivityPage() {
  const { period } = usePeriod();
  const [by, setBy] = useState<'week' | 'month' | undefined>(undefined);
  const query = useStats<TrainingOverTime>('/v1/stats/training', { ...periodQuery(period), by });
  return (
    <>
      <PageHeader title={t('Activity')} back={useBackToProgress()} />
      <StatsBar dates={query.data?.period} isLoading={query.isPlaceholderData} />
      {query.isPending ? (
        <PageLoader label={t('Loading activity…')} />
      ) : query.isError ? (
        <ErrorState error={query.error} onRetry={() => void query.refetch()} />
      ) : (
        <div className="space-y-8 lg:space-y-10">
          <OverTime
            training={query.data}
            by={isMonthly(query.data.series) ? 'month' : 'week'}
            onBy={setBy}
          />
          <YearActivity />
          <TrainingTimes training={query.data} />
          <ProgramWeeks weeks={query.data.program_weeks} />
        </div>
      )}
    </>
  );
}

function OverTime({
  training,
  by,
  onBy,
}: {
  training: TrainingOverTime;
  by: 'week' | 'month';
  onBy: (by: 'week' | 'month') => void;
}) {
  const [metric, setMetric] = useState<Metric>('workouts');
  const shown = metric === 'adherence' && training.totals.planned === 0 ? 'workouts' : metric;
  return (
    <section aria-label={t('Over time')} className="min-w-0">
      <MetricTabs training={training} metrics={METRICS} value={shown} onChange={setMetric} />
      <div className="mb-1 mt-3 flex justify-end">
        <Segmented
          options={[
            { value: 'week', label: t('By week') },
            { value: 'month', label: t('By month') },
          ]}
          value={by}
          onChange={onBy}
          className="w-48 lg:w-auto"
        />
      </div>
      <MetricChart training={training} metric={shown} height={240} />
    </section>
  );
}
