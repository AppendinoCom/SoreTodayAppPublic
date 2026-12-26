import { ArrowLeft, Check, Info } from 'lucide-react';
import { useEffect, useRef } from 'react';
import { Link, useLocation, useParams } from 'react-router-dom';
import { ApiProblem } from '../../api/client';
import type { CatalogPlanAdded, CatalogPlanDetail } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { ManagedBanner } from '../../coaching/CoachBanner';
import { useManagedByCoach } from '../../coaching/useCoaching';
import { daysOf } from '../../planView/planDay';
import { PlanDays } from '../../planView/PlanDays';
import { PlanWeeks } from '../../planView/PlanWeeks';
import { PlanDescription } from '../../planView/ProgramText';
import { Techniques } from '../../planView/Techniques';
import { useWeekInAddress } from '../../planView/useWeekInAddress';
import { useEffortShown } from '../../prefs/EffortShown';
import { ProgramUpdateLink } from '../../programs/ProgramUpdateLink';
import { NoticeLine } from '../../ui/NoticeLine';
import { EmptyState, ErrorState, PageHeader, PageLoader, Spinner } from '../../ui/States';
import { AddRoutine } from './AddRoutine';
import { addedLink, addedText, addLabel, ownedNote } from './addWords';
import { filterOf, searchOf } from './planFilter';
import { factsText, unitOf } from './planWords';
import { useAddPlan, useCatalogPlan, useFollowedProgram } from './useCatalogPlan';
import { t } from '../../text/text';

/** Back to the plans as they were filtered: the filter came along in the address. */
function BackToPlans() {
  const { search } = useLocation();
  const to = `/workouts/ready-made${searchOf(filterOf(new URLSearchParams(search)))}`;
  return (
    <Link to={to} className="link inline-flex items-center gap-1 text-sm">
      <ArrowLeft size={14} /> {t('Ready-made plans')}
    </Link>
  );
}

/** `/workouts/ready-made/:id`: one ready-made plan week by week, and adding it. */
export function ReadyPlanPage() {
  const { id = '' } = useParams();
  const { week, setWeek } = useWeekInAddress(1);
  const query = useCatalogPlan(id, week);
  if (query.isPending) return <PageLoader label={t('Loading plan…')} />;
  if (query.isError) {
    const isGone = query.error instanceof ApiProblem && query.error.status === 404;
    return (
      <>
        <PageHeader title={t('Ready-made plan')} back={<BackToPlans />} />
        {isGone ? (
          <EmptyState
            title={t('There is no such plan')}
            body={t('Its address is mistyped, or the plan is not offered to you.')}
          />
        ) : (
          <ErrorState error={query.error} onRetry={() => void query.refetch()} />
        )}
      </>
    );
  }
  return <ReadyPlan key={id} plan={query.data} onWeek={setWeek} />;
}

function ReadyPlan({ plan, onWeek }: { plan: CatalogPlanDetail; onWeek: (week: number) => void }) {
  const managed = useManagedByCoach();
  const effort = useEffortShown();
  const { added, adding, addPlan, addRoutine } = useAddPlan(plan.id);
  const mayAdd = !managed.managed && !managed.loading;
  const days = daysOf(plan, effort);
  return (
    <>
      <ManagedBanner coach={managed.managed ? managed.coach : null} />
      <PageHeader
        title={plan.name}
        desktopMeta={factsText(plan)}
        subtitle={factsText(plan)}
        back={<BackToPlans />}
        actions={
          mayAdd && (
            <AddButton
              plan={plan}
              routines={days.length}
              isAdding={adding === 'plan'}
              disabled={adding !== null}
              onAdd={addPlan}
            />
          )
        }
      />
      {mayAdd && <PlanNotice plan={plan} added={added?.routineId === null ? added.result : null} />}
      <div className="space-y-5 lg:space-y-8">
        <div className="space-y-2">
          {plan.summary && <p className="max-w-2xl text-body-sm">{plan.summary}</p>}
          {plan.description && <PlanDescription text={plan.description} />}
        </div>
        <PlanWeeks
          weeks={plan.week_list}
          unit={unitOf(plan)}
          picked={plan.week.number}
          onPick={onWeek}
        />
        <PlanDays
          {...{ days, effort }}
          actionsOf={
            mayAdd && plan.form === 'folder'
              ? (day) => <AddRoutine {...{ day, adding, added }} onAdd={addRoutine} />
              : undefined
          }
        />
        <Techniques techniques={plan.techniques} />
      </div>
    </>
  );
}

function AddButton({
  plan,
  routines,
  isAdding,
  disabled,
  onAdd,
}: {
  plan: CatalogPlanDetail;
  routines: number;
  isAdding: boolean;
  disabled: boolean;
  onAdd: () => void;
}) {
  const client = useAuth().activeClient?.label ?? null;
  const followed = useFollowedProgram();
  if (plan.form === 'program' && plan.owned_program_id !== null)
    return (
      <Link
        to={`/workouts/programs/${encodeURIComponent(plan.owned_program_id)}`}
        className="btn btn-primary"
      >
        {client === null ? t('Open my program') : t('Open program')}
      </Link>
    );
  return (
    <button type="button" className="btn btn-primary" disabled={disabled} onClick={onAdd}>
      {isAdding && <Spinner className="h-4 w-4" />}
      {addLabel(plan, { routines, client, startsIt: followed === null })}
    </button>
  );
}

/** What was just added and where it is; before that, that the lifter has the plan already. */
function PlanNotice({ plan, added }: { plan: CatalogPlanDetail; added: CatalogPlanAdded | null }) {
  const client = useAuth().activeClient?.label ?? null;
  const followed = useFollowedProgram();
  const line = useRef<HTMLDivElement>(null);
  useEffect(() => {
    // The button pressed is gone where a program is added only once; the keyboard goes on from here.
    if (added !== null && document.activeElement === document.body) line.current?.focus();
  }, [added]);
  const text =
    added === null
      ? ownedNote(plan, client)
      : addedText(added, plan.name, { client, followed: followed?.name ?? null });
  const link = added && addedLink(added);
  // An owned program is opened by the button of the page itself.
  const isLinked = link !== null && plan.owned_program_id === null;
  return (
    <div role="status" ref={line} tabIndex={-1}>
      {text !== null && (
        <NoticeLine
          icon={added ? Check : Info}
          tone={added ? 'ac' : 'mu'}
          ruled
          className="mb-5"
          actions={
            isLinked ? (
              <Link to={link.to} className="btn btn-secondary btn-sm">
                {link.label}
              </Link>
            ) : (
              plan.owned_program_id && <ProgramUpdateLink programId={plan.owned_program_id} />
            )
          }
        >
          {text}
        </NoticeLine>
      )}
    </div>
  );
}
