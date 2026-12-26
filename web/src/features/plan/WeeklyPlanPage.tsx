import { useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import type { WeekPlan } from '../../api/types';
import { useCardioCatalogue, useCardioWeek } from '../../cardio/useCardio';
import { ManagedBanner } from '../../coaching/CoachBanner';
import { useDayNotes } from '../../coaching/useDayNotes';
import { useManagedByCoach } from '../../coaching/useCoaching';
import { addDays, startOfWeek, todayString } from '../../lib/format';
import { useStart } from '../../live/start/startContext';
import { PlanCheckSection } from '../../planCheck/PlanCheckBrief';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { ErrorState, PageLoader } from '../../ui/States';
import {
  PlannerNotice,
  plannerStep,
  WeekSummary,
  type CardioHint,
  type PlannerStep,
} from './PlannerLine';
import type { WeekMenuActions } from './itemMenu';
import { PlannerSetup } from './PlannerSetup';
import { RoutineWeekSection } from './RoutineWeekSection';
import { WeekPlanHeader } from './WeeklyPlanParts';
import { WeekTable } from './WeekTable';
import type { PlanWords } from './planText';
import { cardioDayOf, freeDay } from './planWeek';
import { usePlanItemActions, useRoutines } from './usePlanItem';
import { useSavePlannerSetup } from './usePlannerSetup';
import { useRoutineWeek, useRoutineWeekChange } from './useRoutineWeek';
import { useWeekPlan, useWeekPlanActions } from './useWeekPlan';
import { itemsOf } from './weekChange';
import { isPlanned } from './weekText';
import { t } from '../../text/text';

/** The week shown: the one an item was just changed in, else this one. */
function useWeekStart() {
  const location = useLocation();
  const day = (location.state as { day?: string } | null)?.day ?? todayString();
  return useState(() => startOfWeek(day));
}

/** What names the items of the week, and the session its cardio lacks. */
function useWeekWords(weekStart: string, today: string) {
  const { prefs } = usePreferences();
  const routines = useRoutines();
  const catalogue = useCardioCatalogue();
  const cardio = useCardioWeek(cardioDayOf(weekStart, today));
  const words: PlanWords = {
    catalogue: catalogue.data,
    routines: routines.data?.routines ?? [],
    unit: prefs.distanceUnit,
  };
  /** Only where nobody plans the week's cardio: the planner fills it on its own. */
  const hintFor = (week: WeekPlan, newDay: string | null): CardioHint | null => {
    const suggestion = cardio.data?.suggestion;
    if (!suggestion || !catalogue.data || newDay === null || isPlanned(week)) return null;
    return { suggestion, activities: catalogue.data.activities, day: newDay };
  };
  return { words, hintFor };
}

/** The week of routines, under this week's plan. */
function OwnWeek({
  words,
  isAccepted,
  readOnly,
}: {
  words: PlanWords;
  isAccepted: boolean;
  readOnly: boolean;
}) {
  const week = useRoutineWeek();
  const change = useRoutineWeekChange();
  const isRead = readOnly || week.data?.is_managed === true;
  // Who only reads the plan has no routine to make first.
  if (!week.data || (isRead && words.routines.length === 0)) return null;
  return (
    <RoutineWeekSection
      week={week.data}
      routines={words.routines}
      isAccepted={isAccepted}
      readOnly={isRead}
      isBusy={change.isPending}
      onChange={(input) => change.mutate(input)}
      check={<PlanCheckSection plan={{ kind: 'week' }} className="mt-5 lg:mt-6" />}
    />
  );
}

/** The planner over the week: its questions, what it offers and the week in numbers. */
function Planner({
  week,
  step,
  hint,
  isAsking,
  onAsk,
}: {
  week: WeekPlan;
  step: PlannerStep;
  hint: CardioHint | null;
  /** Whether its questions are open. */
  isAsking: boolean;
  onAsk: (asks: boolean) => void;
}) {
  const { accept, isBusy } = useWeekPlanActions(week);
  const setup = useSavePlannerSetup(() => onAsk(false));
  return (
    <>
      {isAsking && (
        <PlannerSetup
          setup={week.setup}
          isBusy={setup.isPending}
          onSave={(answers) => setup.mutate(answers)}
          onClose={() => onAsk(false)}
        />
      )}
      {!(isAsking && step === 'setup') && (
        <PlannerNotice
          step={step}
          isBusy={isBusy}
          onSetup={() => onAsk(true)}
          onAccept={() => accept.mutate()}
        />
      )}
      <WeekSummary
        week={week}
        step={step}
        hint={hint}
        isBusy={isBusy}
        onAgain={() => accept.mutate()}
        onSettings={() => onAsk(!isAsking)}
      />
    </>
  );
}

/** What the lifter changes from the week itself. */
function useWeekMenu(week: WeekPlan): WeekMenuActions {
  const { change } = useWeekPlanActions(week);
  const { mark, remove } = usePlanItemActions(() => undefined);
  const navigate = useNavigate();
  const trains = useStart() !== null;
  return {
    change: (input) => change.mutate(input),
    // The planner is the lifter's own: a coach takes the item itself off the week.
    remove: (item) =>
      week.is_managed
        ? remove.mutate({ item, following: false })
        : change.mutate({ type: 'remove', id: item.id }),
    mark: (item, state) => mark.mutate({ item, ...state }),
    open: trains ? (path) => void navigate(path) : null,
  };
}

function WeekView({
  week,
  readOnly,
  onShift,
  onToday,
}: {
  week: WeekPlan;
  readOnly: boolean;
  onShift: (days: number) => void;
  onToday: () => void;
}) {
  const { today, week_start: weekStart } = week;
  const [asks, setAsks] = useState(false);
  const { words, hintFor } = useWeekWords(weekStart, today);
  const notes = useDayNotes(weekStart, addDays(weekStart, 6));
  const menu = useWeekMenu(week);
  const step = plannerStep(week, !readOnly);
  const isAsking = asks && step !== 'none';
  const newDay = readOnly ? null : freeDay(weekStart, today, itemsOf(week));
  return (
    <>
      <WeekPlanHeader
        newDay={newDay}
        isMain={step !== 'accept' && !(isAsking && step === 'setup')}
        onShift={onShift}
        onToday={onToday}
        weekStart={weekStart}
      />
      <Planner
        week={week}
        step={step}
        hint={hintFor(week, newDay)}
        isAsking={isAsking}
        onAsk={setAsks}
      />
      <WeekTable
        week={week}
        notes={notes.data?.notes ?? []}
        words={words}
        actions={readOnly ? null : menu}
      />
      {week.is_current && (
        <OwnWeek words={words} isAccepted={week.is_accepted} readOnly={readOnly} />
      )}
    </>
  );
}

export function WeeklyPlanPage() {
  const managed = useManagedByCoach();
  const [weekStart, setWeekStart] = useWeekStart();
  const plan = useWeekPlan(weekStart);
  if (plan.isPending) return <PageLoader label={t('Loading the week…')} />;
  if (plan.isError) return <ErrorState error={plan.error} onRetry={() => void plan.refetch()} />;
  return (
    <>
      <ManagedBanner coach={managed.coach} />
      <WeekView
        week={plan.data}
        readOnly={managed.managed || managed.loading}
        onShift={(delta) => setWeekStart((current) => addDays(current, delta))}
        onToday={() => setWeekStart(startOfWeek(todayString()))}
      />
    </>
  );
}
