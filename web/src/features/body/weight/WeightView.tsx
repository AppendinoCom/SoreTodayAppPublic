import type { ReactNode } from 'react';
import type { BodyWeightTrend } from '../../../api/types';
import { formatDay, formatMonthDay } from '../../../lib/format';
import { formatWeightOf, type WeightUnit } from '../../../prefs/appPrefs';
import { Change, Figures, type Figure } from '../../../stats/Figures';
import { periodQuery } from '../../../stats/period';
import { StatsBar } from '../../../stats/StatsBar';
import { usePeriod, useStats, useUnits } from '../../../stats/useStats';
import { PageColumns } from '../../../ui/PageColumns';
import { EmptyState, ErrorState, PageLoader } from '../../../ui/States';
import { DIRECTION_TONE, weightChange } from '../weightText';
import { Composition } from './Composition';
import { GoalSection } from './GoalSection';
import { LogWeight } from './LogWeight';
import { WeighIns } from './WeighIns';
import { WeightAverages } from './WeightAverages';
import { WeightChart } from './WeightChart';
import { WeightRange } from './WeightRange';
import { t, tc } from '../../../text/text';

/** The body weight: where it is, how fast it moves, every weigh-in and a place to log one. */
export function WeightView({ tabs }: { tabs: ReactNode }) {
  const { period } = usePeriod();
  const query = useStats<BodyWeightTrend>('/v1/body-weights/trend', periodQuery(period));
  return (
    <>
      <StatsBar
        dates={query.data?.period}
        isLoading={query.isPlaceholderData}
        tabs="none"
        start={tabs}
      />
      {query.isPending ? (
        <PageLoader label={t('Loading weigh-ins…')} />
      ) : query.isError ? (
        <ErrorState error={query.error} onRetry={() => void query.refetch()} />
      ) : (
        <PageColumns
          main={
            <>
              {/* Logging is the first thing on a window too narrow for the side column. */}
              <div className="wide:hidden">
                <LogWeight />
              </div>
              <Weight data={query.data} />
            </>
          }
          aside={
            <>
              <div className="hidden wide:block">
                <LogWeight />
              </div>
              <GoalSection goal={query.data.goal} />
              <WeightRange data={query.data} />
            </>
          }
        />
      )}
    </>
  );
}

function Weight({ data }: { data: BodyWeightTrend }) {
  const unit = useUnits().weight;
  if (data.latest === null)
    return (
      <EmptyState
        title={t('No weigh-ins yet')}
        body={t('Log one here or in the app; both sync.')}
      />
    );
  return (
    <>
      <Figures items={figuresOf(data, unit)} />
      <WeightChart data={data} />
      <WeightAverages data={data} />
      <Composition />
      <WeighIns data={data} />
    </>
  );
}

/** Where the weight is and how its average moves; a change is coloured only against a goal. */
function figuresOf(data: BodyWeightTrend, unit: WeightUnit): Figure[] {
  const { latest, week_change: week, month_change: month, rate } = data;
  const change = (key: string, label: string, value: typeof week): Figure[] =>
    value === null
      ? []
      : [
          {
            key,
            label,
            value: (
              <Change
                tone={value.direction === 'neutral' ? 'ink' : DIRECTION_TONE[value.direction]}
              >
                {weightChange(value.change, unit)}
              </Change>
            ),
            detail: t('since {day}', { day: formatMonthDay(value.since) }),
          },
        ];
  return [
    ...(latest === null
      ? []
      : [
          {
            key: 'latest',
            label: t('Latest'),
            value: formatWeightOf(latest.kilograms, unit),
            detail: formatDay(latest.day),
          },
          {
            key: 'average',
            label: t('7-day average'),
            value: formatWeightOf(latest.average, unit),
          },
        ]),
    ...change('week', t('In a week'), week),
    ...change('month', t('In 4 weeks'), month),
    ...(rate === null
      ? []
      : [
          {
            key: 'rate',
            label: tc('speed', 'Rate'),
            value: t('{change} a week', { change: weightChange(rate.kilograms_per_week, unit) }),
            detail: t(
              '{weighIns, plural, one{{weighIns} weigh-in} other{{weighIns} weigh-ins}} in {days, plural, one{{days} day} other{{days} days}}',
              {
                weighIns: rate.weigh_ins,
                days: rate.days,
              },
            ),
          },
        ]),
  ];
}
