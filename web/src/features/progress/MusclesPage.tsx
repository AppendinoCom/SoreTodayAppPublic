import type { MusclesOverTime } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useBackToProgress } from '../../stats/BackToProgress';
import { useStats } from '../../stats/useStats';
import { PageColumns } from '../../ui/PageColumns';
import { ErrorState, PageHeader, PageLoader } from '../../ui/States';
import { MuscleBoard } from './muscles/MuscleBoard';
import { MuscleStatsBar, useMusclePeriod } from './muscles/MusclePeriods';
import { MuscleWeeks } from './muscles/MuscleWeeks';
import { HowCounted, NotLately } from './muscles/MusclesAside';
import { PlanAgainstDone } from './muscles/PlanAgainstDone';
import { t } from '../../text/text';

/** Every muscle: how much work it got, how often, whether it is rested and how its lifts move. */
export function MusclesPage() {
  const period = useMusclePeriod();
  const isOwn = useAuth().activeClient === null;
  const query = useStats<MusclesOverTime>('/v1/stats/muscles', period.query);
  return (
    <>
      <PageHeader title={t('Muscles')} back={useBackToProgress()} />
      <MuscleStatsBar dates={query.data?.period} isLoading={query.isPlaceholderData} />
      {query.isPending ? (
        <PageLoader label={t('Loading muscles…')} />
      ) : query.isError ? (
        <ErrorState error={query.error} onRetry={() => void query.refetch()} />
      ) : (
        <div className="space-y-6 lg:space-y-10">
          <MuscleBoard data={query.data} />
          <PageColumns
            main={
              <>
                <MuscleWeeks data={query.data} />
                <PlanAgainstDone data={query.data} />
              </>
            }
            aside={
              <>
                <NotLately muscles={query.data.muscles} />
                <HowCounted data={query.data} showLink={isOwn} />
              </>
            }
          />
        </div>
      )}
    </>
  );
}
