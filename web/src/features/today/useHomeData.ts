import { useQuery } from '@tanstack/react-query';
import { usePlanUnit } from '../../programs/useProgramDocuments';
import type { Routine, TodayPlan, WeekPlan, Workout, WorkoutPage } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useCardioCatalogue } from '../../cardio/useCardio';
import { useExerciseCatalog } from '../../catalog/useExerciseCatalog';
import { useManagedByCoach } from '../../coaching/useCoaching';
import { dayString, startOfWeek, todayString, weekDays } from '../../lib/format';
import { effortOf } from '../../prefs/effort';
import { useStart } from '../../live/start/startContext';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { useRunDays } from '../../programs/runDays';
import { isWaiting } from '../../programs/runWaits';
import { useEasedSlots } from '../../wellness/useReadiness';
import { dayDone, isDayBehind, type DayDone, type DoneContext } from './dayDone';
import {
  afterToday,
  namesOf,
  upNextOf,
  type ProgramToday,
  type UpNext,
  type UpNextContext,
} from './homeView';
import { keptItems, programDaysOf, weekColumns, type HomeItem, type WeekColumn } from './homeWeek';
import type { NextTraining } from './restView';
import { useDoneContext } from './useDoneContext';
import { missedText, weekSumText } from './weekNotes';

/** The queries Today shares on every width: the day's plan, the week, the last workouts. */
function useTodayQueries() {
  const { api } = useAuth();
  const today = todayString();
  const weekStart = startOfWeek(today);
  return {
    today,
    weekStart,
    plan: useQuery({
      queryKey: ['plan-today', today],
      queryFn: () => api.get<TodayPlan>('/v1/plan/today', { day: today }),
    }),
    week: useQuery({
      queryKey: ['week-plan', weekStart, today],
      queryFn: () => api.get<WeekPlan>('/v1/week-plan', { day: weekStart, today }),
    }),
    recent: useQuery({
      queryKey: ['workouts', 'recent'],
      queryFn: () => api.get<WorkoutPage>('/v1/workouts', { limit: 14 }),
    }),
  };
}

export interface HomeData {
  plan: TodayPlan;
  next: UpNext;
  week: WeekColumn[];
  /** What the week holds, by the lifter or their coach. */
  items: HomeItem[];
  /** The days of the last workouts. */
  trainedDays: ReadonlySet<string>;
  managed: boolean;
  today: TodaySoFar;
  /** `2 of 4 lifting days · 45 of 90 min cardio`. */
  weekSum: string | null;
}

/** What is behind the lifter: yesterday's plan left undone, and what was trained today. */
export interface TodaySoFar {
  done: DayDone | null;
  /** Nothing of today is left: Home says what was done, and what comes after today. */
  isBehind: boolean;
  after: NextTraining | null;
  missed: string | null;
}

/** What the training up next is named and measured by, besides the plan itself. */
function useUpNextContext(
  program: ProgramToday | null,
  own: Pick<UpNextContext, 'week' | 'routines'>,
) {
  const runDays = useRunDays(program?.program_id ?? null);
  const planUnit = usePlanUnit(program?.program_id);
  const { nameOf } = useExerciseCatalog();
  const catalogue = useCardioCatalogue().data;
  const { managed } = useManagedByCoach();
  const { prefs } = usePreferences();
  const trains = useStart() !== null;
  return {
    ...{ ...own, catalogue, planUnit, managed, trains },
    exerciseName: nameOf,
    weekCount: runDays.data?.weeks.length ?? null,
    effort: (chosen) => effortOf(prefs, chosen),
    unit: prefs.weightUnit,
  } satisfies UpNextContext;
}

/** The training up next, with the exercises as today's Readiness makes them. */
function useUpNext(plan: TodayPlan | undefined, context: UpNextContext): UpNext | null {
  const planned = plan ? upNextOf(plan, context) : null;
  const eased = useEasedSlots(planned?.start ? planned.slots.map((slot) => slot.document) : []);
  return plan && eased ? upNextOf(plan, { ...context, eased }) : planned;
}

/** Today as far as it went. */
function todaySoFar(
  plan: TodayPlan,
  context: UpNextContext,
  log: { workouts: readonly Workout[] } & DoneContext,
): TodaySoFar {
  const { week } = context;
  const { workouts } = log;
  const done = dayDone(workouts, plan.day, log);
  const running = workouts.find((workout) => workout.completed_at === null);
  const isAhead = running !== undefined && running.day_id !== null;
  const items = keptItems(week).filter((item) => item.day === plan.day);
  return {
    done,
    isBehind: done !== null && isDayBehind(plan, week, { items, isAhead }),
    after: week ? afterToday(week, plan, context) : null,
    missed: week && !running ? missedText(week, namesOf(context)) : null,
  };
}

/** What Home shows of the training plan; null until the plan of the day and the week are in. */
export function useHomeData() {
  const { api } = useAuth();
  const queries = useTodayQueries();
  const plan = queries.plan.data;
  const program = plan?.program ?? null;
  const routinesQuery = useQuery({
    queryKey: ['routines'],
    queryFn: () => api.get<{ routines: Routine[] }>('/v1/routines'),
  });
  const workouts = queries.recent.data?.workouts ?? [];
  const log = useDoneContext(workouts);
  const routines = routinesQuery.data?.routines ?? [];
  const week = queries.week.data;
  const context = useUpNextContext(program, { week, routines });
  const next = useUpNext(queries.week.isPending ? undefined : plan, context);
  const data: HomeData | null =
    plan && next
      ? {
          plan,
          next,
          items: keptItems(week),
          managed: context.managed,
          today: todaySoFar(plan, context, { workouts, ...log }),
          weekSum: week ? weekSumText(week, context.planUnit === 'Cycle') : null,
          trainedDays: new Set(workouts.map((w) => dayString(new Date(w.started_at)))),
          week: weekColumns({
            days: weekDays(queries.weekStart),
            today: queries.today,
            workouts: workouts.map((workout) => ({
              id: workout.id,
              day: dayString(new Date(workout.started_at)),
              title: log.titleOf(workout),
              finished: workout.completed_at !== null,
            })),
            items: keptItems(week),
            programDays: programDaysOf(week),
            standing: plan.week_plan.week,
            routineName: (id) => routines.find((routine) => routine.id === id)?.name,
            catalogue: context.catalogue,
            hasProgram: program !== null && !isWaiting(program),
          }),
        }
      : null;
  return { data, error: queries.plan.error, refetch: () => void queries.plan.refetch() };
}
