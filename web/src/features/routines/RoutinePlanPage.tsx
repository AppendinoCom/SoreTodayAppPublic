import { ArrowLeft, Pencil } from 'lucide-react';
import { useQuery } from '@tanstack/react-query';
import { Link, useParams } from 'react-router-dom';
import type { CatalogPlanDay, Routine } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { ManagedBanner } from '../../coaching/CoachBanner';
import { useManagedByCoach } from '../../coaching/useCoaching';
import { StartButton } from '../../live/start/StartButton';
import { PlanCheckSection } from '../../planCheck/PlanCheckBrief';
import { PlanDays } from '../../planView/PlanDays';
import { useReadPlan } from '../../planView/useReadPlan';
import { EffortFor } from '../../prefs/EffortShown';
import { EmptyState, ErrorState, PageHeader, PageLoader } from '../../ui/States';
import { routineText } from '../../text/planTexts';
import { t } from '../../text/text';

const NO_TECHNIQUES = [] as const;

const BackToRoutines = () => (
  <Link to="/workouts/routines" className="link inline-flex items-center gap-1 text-sm">
    <ArrowLeft size={14} aria-hidden /> {t('Routines')}
  </Link>
);

/** `/workouts/routines/:id/plan`: a routine to read and to start. */
export function RoutinePlanPage() {
  const { id = '' } = useParams();
  const { api } = useAuth();
  const query = useQuery({
    queryKey: ['routine', id],
    queryFn: () => api.get<Routine>(`/v1/routines/${encodeURIComponent(id)}`),
  });
  if (query.isPending) return <PageLoader label={t('Loading routine…')} />;
  if (query.isError)
    return (
      <>
        <PageHeader title={t('Routine')} back={<BackToRoutines />} />
        <ErrorState error={query.error} onRetry={() => void query.refetch()} />
      </>
    );
  return (
    <EffortFor own={query.data.document.effort}>
      <RoutinePlan routine={query.data} />
    </EffortFor>
  );
}

function RoutinePlan({ routine }: { routine: Routine }) {
  const managed = useManagedByCoach();
  const document = { slots: [], ...routine.document } as unknown as CatalogPlanDay;
  const plan = useReadPlan([document], {
    techniques: NO_TECHNIQUES,
    loads: routine.percent_loads,
  });
  if (plan.isLoading) return <PageLoader label={t('Loading routine…')} />;
  return (
    <>
      <ManagedBanner coach={managed.managed ? managed.coach : null} />
      <PageHeader
        title={routineText(routine.name)}
        back={<BackToRoutines />}
        actions={
          <>
            {!managed.managed && !managed.loading && (
              <Link
                to={`/workouts/routines/${encodeURIComponent(routine.id)}`}
                className="btn btn-secondary"
              >
                <Pencil size={15} aria-hidden /> {t('Edit')}
              </Link>
            )}
            {plan.days.length > 0 && (
              <StartButton request={{ from: 'routine', routineId: routine.id }} />
            )}
          </>
        }
      />
      {plan.days.length === 0 && <EmptyState title={t('No exercises yet')} />}
      <PlanDays
        days={plan.days}
        title={t('Exercises')}
        effort={plan.effort}
        exerciseTo={plan.exerciseTo}
      />
      <PlanCheckSection plan={{ kind: 'routine', id: routine.id }} className="mt-5 lg:mt-8" />
    </>
  );
}
