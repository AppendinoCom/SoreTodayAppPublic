import { ChevronRight, TrendingUp } from 'lucide-react';
import { Link } from 'react-router-dom';
import type {
  ActivityYear,
  BodyWeightTrend,
  CardioOverTime,
  MusclesOverTime,
  RecordEvents,
  TrainingOverTime,
  TrainingProgress,
} from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { periodQuery } from '../../stats/period';
import { PROGRESS_PARTS } from '../../stats/ProgressTabs';
import { RecoverySection } from '../../stats/RecoverySection';
import { StatsBar } from '../../stats/StatsBar';
import { usePeriod, useStats } from '../../stats/useStats';
import { PageColumns } from '../../ui/PageColumns';
import { Section } from '../../ui/Section';
import { EmptyState, ErrorState, PageLoader } from '../../ui/States';
import {
  CardioSection,
  ConsistencySection,
  LatestRecordsSection,
  WeightSection,
} from './overview/OverviewAside';
import {
  InsightsSection,
  KeyLiftsSection,
  TrainingFigures,
  VerdictLine,
} from './overview/OverviewMain';
import { MusclesSection } from './overview/OverviewMuscles';
import { t } from '../../text/text';

/** Everything Progress knows of the period at a glance, each part leading to its own page. */
export function ProgressOverview() {
  const { period } = usePeriod();
  const query = periodQuery(period);
  const training = useStats<TrainingOverTime>('/v1/stats/training', query);
  if (training.isPending) return <PageLoader label={t('Loading progress…')} />;
  if (training.isError)
    return <ErrorState error={training.error} onRetry={() => void training.refetch()} />;
  return (
    <>
      <StatsBar
        dates={training.data.period}
        isLoading={training.isPlaceholderData}
        tabs="desktop"
      />
      {training.data.first_day === null ? (
        <EmptyState
          icon={<TrendingUp />}
          title={t('Your progress shows here')}
          body={t(
            'After a few workouts you see which muscles grow, how your key lifts move and your weekly sets.',
          )}
        />
      ) : (
        <Overview training={training.data} query={query} />
      )}
    </>
  );
}

function Overview({ training, query }: { training: TrainingOverTime; query: { weeks?: number } }) {
  const isOwn = useAuth().activeClient === null;
  const progress = useStats<TrainingProgress>('/v1/stats/progress', query);
  const muscles = useStats<MusclesOverTime>('/v1/stats/muscles', query);
  const records = useStats<RecordEvents>('/v1/stats/record-events', query);
  const cardio = useStats<CardioOverTime>('/v1/stats/cardio', query);
  const activity = useStats<ActivityYear>('/v1/stats/activity');
  const weight = useStats<BodyWeightTrend>('/v1/body-weights/trend', query);
  return (
    <PageColumns
      main={
        <>
          {progress.data && <VerdictLine progress={progress.data} showLink={isOwn} />}
          <TrainingFigures training={training} />
          {progress.data && <InsightsSection insights={progress.data.insights} />}
          {muscles.data && <MusclesSection data={muscles.data} />}
          {progress.data && <KeyLiftsSection lifts={progress.data.key_lifts} />}
        </>
      }
      aside={
        <>
          {activity.data && <ConsistencySection activity={activity.data} run={training.run} />}
          {muscles.data && <RecoverySection muscles={muscles.data.muscles} />}
          {records.data && <LatestRecordsSection records={records.data} />}
          {cardio.data && <CardioSection cardio={cardio.data} />}
          {weight.data && <WeightSection trend={weight.data} showLink={isOwn} />}
          <PartsOnPhone isOwn={isOwn} />
        </>
      }
    />
  );
}

/** Ways to the parts of Progress and the pages next to it, below `lg`. */
function PartsOnPhone({ isOwn }: { isOwn: boolean }) {
  const { link } = usePeriod();
  const parts = [
    ...PROGRESS_PARTS.filter((part) => part.to !== '/progress'),
    ...(isOwn ? [{ to: '/body', label: t('Body weight and measurements') }] : []),
  ];
  return (
    <Section title={t('More')} className="lg:hidden">
      <ul>
        {parts.map((part) => (
          <li key={part.to} className="border-b border-line">
            <Link
              to={link(part.to)}
              className="flex items-center justify-between py-3 text-sm hover:text-acd"
            >
              {part.label}
              <ChevronRight size={16} className="text-li" aria-hidden />
            </Link>
          </li>
        ))}
      </ul>
    </Section>
  );
}
