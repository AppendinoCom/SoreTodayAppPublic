import { useQuery } from '@tanstack/react-query';
import { ArrowLeft, Pencil } from 'lucide-react';
import type { ComponentProps, ReactNode } from 'react';
import { Link, useParams, useSearchParams } from 'react-router-dom';
import { ApiProblem } from '../../api/client';
import type { ProgramWeekView, RunDays } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { ManagedBanner } from '../../coaching/CoachBanner';
import { useManagedByCoach } from '../../coaching/useCoaching';
import { weekName, type PlanUnit } from '../../editor/planUnit';
import type { PlanDayView } from '../../planView/planDay';
import { PlanCheckSection } from '../../planCheck/PlanCheckBrief';
import { PlanDays } from '../../planView/PlanDays';
import { PlanWeeks, weekTitle } from '../../planView/PlanWeeks';
import { PlanDescription } from '../../planView/ProgramText';
import { Techniques } from '../../planView/Techniques';
import { useReadPlan } from '../../planView/useReadPlan';
import { useWeekInAddress } from '../../planView/useWeekInAddress';
import { EffortFor } from '../../prefs/EffortShown';
import { programPlanPath } from '../../programs/paths';
import { useRunDays } from '../../programs/runDays';
import { useRunSkips } from '../../programs/runSkips';
import { useDayLog } from '../../programs/useDayLog';
import { EmptyState, ErrorState, PageHeader, PageLoader } from '../../ui/States';
import { Status } from '../../ui/Status';
import { DAY_STATUS, DayActions } from './DayActions';
import { RowLog, WorkoutOfDay } from './DayLog';
import { programPath, useProgramList } from './useProgramsPage';
import { countOfCycles, countOfWeeks } from '../../text/counts';
import { planText } from '../../text/planTexts';
import { t } from '../../text/text';

/** One week of a program; the week before stays on the page while the next one loads. */
function useProgramWeek(id: string, week: number | null) {
  const { api } = useAuth();
  return useQuery({
    queryKey: ['program', id, 'week', week],
    queryFn: () => api.get<ProgramWeekView>(`/v1/programs/${encodeURIComponent(id)}/weeks/${week}`),
    enabled: week !== null,
    placeholderData: (old, before) => (before?.queryKey[1] === id ? old : undefined),
  });
}

/** The days of the run where the program is the one followed; its week opens first. */
function useFollowedRun(id: string) {
  const programs = useProgramList();
  const isFollowed = programs.data?.programs.some((each) => each.id === id && each.run?.is_active);
  const days = useRunDays(isFollowed ? id : null);
  return {
    run: days.data ?? null,
    isPending: programs.isPending || (isFollowed === true && days.isPending),
  };
}

const Back = ({ to, children }: { to: string; children: ReactNode }) => (
  <Link to={to} className="link inline-flex items-center gap-1 text-sm">
    <ArrowLeft size={14} aria-hidden /> {children}
  </Link>
);

const PROGRAMS = '/workouts/programs';

/** Where a day of the run stands and starting it; nothing for a program not followed. */
function RunDayActions({ run, week, dayId }: { run: RunDays; week: number; dayId: string }) {
  const skips = useRunSkips(run.program_id);
  const days = run.weeks.find(({ week_number }) => week_number === week)?.days ?? [];
  const day = days.find(({ day_id }) => day_id === dayId);
  if (day === undefined) return null;
  return (
    <>
      <Status tone={DAY_STATUS[day.status].tone}>{DAY_STATUS[day.status].label}</Status>
      <DayActions {...{ run, day, week: days, skips }} />
    </>
  );
}

/** `/workouts/programs/:id/plan`: the program read week by week, or one day of it with `day`. */
export function ProgramPlanPage() {
  const { id = '' } = useParams();
  const { run, isPending } = useFollowedRun(id);
  const { week, setWeek } = useWeekInAddress(run?.next?.week_number ?? 1);
  const query = useProgramWeek(id, isPending ? null : week);
  if (query.isError) {
    const isGone = query.error instanceof ApiProblem && query.error.status === 404;
    return (
      <>
        <PageHeader title={t('Program')} back={<Back to={PROGRAMS}>{t('Programs')}</Back>} />
        {isGone ? (
          <EmptyState title={t('There is no such week of a program')} />
        ) : (
          <ErrorState error={query.error} onRetry={() => void query.refetch()} />
        )}
      </>
    );
  }
  if (query.isPending) return <PageLoader label={t('Loading program…')} />;
  return (
    <EffortFor own={query.data.effort}>
      <ProgramPlan program={query.data} run={run} onWeek={setWeek} />
    </EffortFor>
  );
}

interface ProgramPlanProps {
  program: ProgramWeekView;
  run: RunDays | null;
  onWeek: (week: number) => void;
}

function ProgramPlan({ program, run, onWeek }: ProgramPlanProps) {
  const dayId = useSearchParams()[0].get('day');
  const managed = useManagedByCoach();
  const { week, techniques, percent_loads: loads } = program;
  const plan = useReadPlan(week.days, { techniques, loads });
  const unit = program.cycle_days === null ? 'Week' : 'Cycle';
  const day = plan.days.find(({ id }) => id === dayId);
  if (plan.isLoading) return <PageLoader label={t('Loading program…')} />;
  const actionsOf = (each: PlanDayView) =>
    run && <RunDayActions run={run} week={week.number} dayId={each.id} />;
  const edit = !managed.managed && !managed.loading && (
    <Link
      to={`${programPath(program.program_id)}?week=${week.number}${
        day ? `&day=${encodeURIComponent(day.id)}` : ''
      }`}
      className="btn btn-secondary"
    >
      <Pencil size={15} aria-hidden /> {t('Edit')}
    </Link>
  );
  const shown = { effort: plan.effort, exerciseTo: plan.exerciseTo, actionsOf };
  return (
    <>
      <ManagedBanner coach={managed.managed ? managed.coach : null} />
      {day ? (
        <>
          <DayHeader {...{ program, unit, day, edit }} />
          <LoggedDay {...{ run, day, shown }} week={week.number} />
        </>
      ) : (
        <>
          <PageHeader
            title={planText(program.name)}
            desktopMeta={lengthOf(program, unit)}
            subtitle={lengthOf(program, unit)}
            back={<Back to={PROGRAMS}>{t('Programs')}</Back>}
            actions={edit}
          />
          <div className="space-y-5 lg:space-y-8">
            {program.description && <PlanDescription text={planText(program.description)} />}
            <PlanCheckSection plan={{ kind: 'program', id: program.program_id }} />
            <PlanWeeks
              weeks={program.week_list}
              {...{ unit }}
              picked={week.number}
              onPick={onWeek}
            />
            <PlanDays days={plan.days} {...shown} />
            <Techniques techniques={techniques} />
          </div>
        </>
      )}
    </>
  );
}

/** One day of the program with what is logged in it. */
function LoggedDay({
  run,
  week,
  day,
  shown,
}: {
  run: RunDays | null;
  week: number;
  day: PlanDayView;
  shown: Omit<ComponentProps<typeof PlanDays>, 'days'>;
}) {
  const log = useDayLog(run, week, day);
  return (
    <>
      {log.workout && <WorkoutOfDay workout={log.workout} />}
      <PlanDays
        days={[day]}
        title={t('Exercises')}
        logOf={(row) => <RowLog row={row} log={log} />}
        {...shown}
      />
    </>
  );
}

const lengthOf = ({ week_list: weeks }: ProgramWeekView, unit: PlanUnit): string =>
  unit === 'Cycle' ? countOfCycles(weeks.length) : countOfWeeks(weeks.length);

function DayHeader({
  program,
  unit,
  day,
  edit,
}: {
  program: ProgramWeekView;
  unit: PlanUnit;
  day: PlanDayView;
  edit: ReactNode;
}) {
  const week = weekTitle(program.week, unit);
  const about = `${planText(program.name)} · ${week}`;
  return (
    <PageHeader
      title={planText(day.name)}
      desktopMeta={about}
      subtitle={about}
      back={
        <Back to={programPlanPath(program.program_id, program.week.number)}>
          {weekName(unit, program.week.number)}
        </Back>
      }
      actions={edit}
    />
  );
}
