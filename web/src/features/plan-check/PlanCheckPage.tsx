import { ArrowLeft } from 'lucide-react';
import { Link, Navigate, useParams } from 'react-router-dom';
import { ApiProblem } from '../../api/client';
import { ManagedBanner } from '../../coaching/CoachBanner';
import { useManagedByCoach } from '../../coaching/useCoaching';
import { PlanCheckReport } from '../../planCheck/PlanCheckReport';
import { pathOfPlace } from '../../planCheck/places';
import { useHasPlanCheck, useSavedCheck, type CheckedPlan } from '../../planCheck/usePlanCheck';
import { programPlanPath, routinePlanPath } from '../../programs/paths';
import { EmptyState, ErrorState, PageHeader, PageLoader } from '../../ui/States';
import { t } from '../../text/text';

const PLAN = {
  program: { name: t('Program'), gone: t('There is no such program') },
  routine: { name: t('Routine'), gone: t('There is no such routine') },
  week: { name: t('Weekly plan'), gone: '' },
} as const;

type Checked = Exclude<CheckedPlan, { kind: 'current' }>;

const planPath = (plan: Checked): string => {
  if (plan.kind === 'week') return '/workouts/plan';
  return plan.kind === 'program' ? programPlanPath(plan.id) : routinePlanPath(plan.id);
};

function Header({ plan, name }: { plan: Checked; name: string }) {
  return (
    <PageHeader
      title={t('Plan check')}
      subtitle={plan.kind === 'week' ? undefined : name}
      desktopMeta={plan.kind === 'week' ? t('Routines by day') : name}
      back={
        <Link to={planPath(plan)} className="link inline-flex items-center gap-1 text-sm">
          <ArrowLeft size={14} aria-hidden /> {PLAN[plan.kind].name}
        </Link>
      }
    />
  );
}

/**
 * `/workouts/programs/:id/check`, `/workouts/routines/:id/check` and `/workouts/plan/check`: a plan
 * as it is saved. A finding opens the editor there, or the plan to read for who only reads it.
 */
export function PlanCheckPage({ kind }: { kind: Checked['kind'] }) {
  const { id = '' } = useParams();
  const plan: Checked = kind === 'week' ? { kind } : { kind, id };
  const has = useHasPlanCheck();
  const managed = useManagedByCoach();
  const { data: check, error, isPending, refetch } = useSavedCheck(plan, 'full');
  if (!has) return <Navigate to={planPath(plan)} replace />;
  if (isPending || managed.loading) return <PageLoader label={t('Checking the plan…')} />;
  if (!check) {
    const isGone = error instanceof ApiProblem && error.status === 404;
    return (
      <>
        <Header plan={plan} name="" />
        {isGone ? (
          <EmptyState title={PLAN[kind].gone} />
        ) : (
          <ErrorState error={error} onRetry={() => void refetch()} />
        )}
      </>
    );
  }
  return (
    <>
      <ManagedBanner coach={managed.managed ? managed.coach : null} />
      <Header plan={plan} name={check.subject.name ?? ''} />
      <PlanCheckReport
        check={check}
        opens={{ to: (place) => pathOfPlace(place, check, managed.managed) }}
      />
    </>
  );
}
