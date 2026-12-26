import { hasDoneCardio, hasLifted, type DayActual } from '../../engine/week-planner/actuals.js';
import { partsOf, weekForecast } from '../../engine/week-planner/forecast.js';
import { isFixed, isRest, minutesOf, type PlanItem } from '../../engine/week-planner/item.js';
import {
  cardioAhead,
  liftingDays,
  statusOf,
  weekTotals,
} from '../../engine/week-planner/progress.js';
import { proposalsView } from './day-proposals.js';
import { missedYesterday } from './missed-yesterday.js';
import type { FollowedProgram, WeekFacts } from './week-facts.js';
import {
  acceptedWeek,
  cardioTargetOf,
  isAccepted,
  liftingSource,
  programAhead,
  proposedWeek,
  statusContext,
} from './week-plan.js';
import type { WeekPlanView } from './week-planner.schemas.js';

/**
 * What the week shows: the accepted week, else the planner's proposal. A week a coach plans, any
 * other week and one before the planner was set up show only what is kept for them.
 */
export function shownWeek(facts: WeekFacts, isManaged: boolean): PlanItem[] {
  if (isAccepted(facts)) return acceptedWeek(facts);
  const isProposed = facts.isCurrent && !isManaged && facts.setup.isSetUp;
  return isProposed ? proposedWeek(facts) : facts.stored;
}

type DayView = WeekPlanView['days'][number];

const didOf = (actual: DayActual | undefined): DayView['did'] =>
  actual !== undefined && (hasLifted(actual) || hasDoneCardio(actual))
    ? {
        lifting: hasLifted(actual),
        work_sets: actual.workSets,
        cardio_minutes: actual.cardioMinutes,
      }
    : null;

function itemsView(facts: WeekFacts, shown: readonly PlanItem[], canChange: boolean) {
  const context = statusContext(facts);
  const stored = new Map(facts.stored.map((item) => [item.id, item]));
  const isAhead = facts.days.some((day) => day >= facts.today);
  return shown.map((item) => {
    const status = statusOf(item, context);
    const kept = stored.get(item.id);
    return {
      ...item,
      status,
      is_own: isFixed(item),
      is_proposed: kept === undefined,
      added_minutes: kept === undefined ? 0 : (minutesOf(item) ?? 0) - (minutesOf(kept) ?? 0),
      can_move: canChange && isAhead && !isRest(item) && status !== 'done' && status !== 'skipped',
    };
  });
}

/**
 * The followed program, while nobody has planned its days: the week has neither lifting nor rest
 * of the planner, kept or offered. A session of cardio alone says nothing about the lifting.
 */
const unplannedProgram = (facts: WeekFacts, shown: readonly PlanItem[]): FollowedProgram | null =>
  isLiftingFree(facts, shown) ? facts.lifting.run : null;

const isLiftingFree = ({ isCurrent }: WeekFacts, shown: readonly PlanItem[]): boolean =>
  isCurrent && !shown.some((item) => !isFixed(item) && item.kind !== 'cardio');

/** The lifter's week of routines while nobody has planned the lifting; null without one. */
function routineTally(facts: WeekFacts, shown: readonly PlanItem[]) {
  const { lifting, days, actuals } = facts;
  const routines = lifting.routineDays.filter(
    ({ day, routineId }) => days.includes(day) && routineId !== null,
  ).length;
  if (lifting.run !== null || routines === 0 || !isLiftingFree(facts, shown)) return null;
  const done = actuals.filter(hasLifted).length;
  return { done, planned: Math.max(done, routines) };
}

/** Its days by calendar day, those the lifter put into the week on their own left out. */
function programDays(facts: WeekFacts, shown: readonly PlanItem[]) {
  const run = unplannedProgram(facts, shown);
  if (run === null) return new Map<string, DayView['program_day']>();
  const ahead = programAhead(run, facts);
  return new Map(
    [...ahead].map(([day, position]) => {
      const { weekNumber, dayId } = position;
      const at = { program_id: run.programId, week_number: weekNumber, day_id: dayId };
      return [day, { ...at, name: run.dayOf(position)?.name ?? dayId }] as const;
    }),
  );
}

function totalsOf(facts: WeekFacts, shown: readonly PlanItem[]): WeekPlanView['totals'] {
  const totals = weekTotals(shown, facts.actuals, cardioTargetOf(facts));
  // Without a plan the week is the program's own, counted as the app's Today counts it.
  const run = unplannedProgram(facts, shown);
  const lifting = run?.tally ?? routineTally(facts, shown) ?? liftingDays(shown, facts.actuals);
  const ahead = cardioAhead(shown, statusContext(facts));
  const target = totals.cardio_minutes_target;
  return {
    lifting_days_done: lifting.done,
    lifting_days: lifting.planned,
    program_week: run?.weekNumber ?? null,
    work_sets: totals.work_sets,
    cardio_minutes_done: totals.cardio_minutes_done,
    cardio_minutes_ahead: ahead,
    cardio_minutes_left: Math.max(0, (target ?? 0) - totals.cardio_minutes_done - ahead),
    cardio_minutes_target: target,
    zone2_minutes_planned: totals.zone2_minutes_planned,
    zone_minutes_done: totals.zone_minutes_done,
  };
}

export function weekView(facts: WeekFacts, isManaged: boolean): WeekPlanView {
  const { today, days, isCurrent, setup, actuals } = facts;
  const shown = shownWeek(facts, isManaged);
  const items = itemsView(facts, shown, isCurrent && !isManaged);
  const forecast = isCurrent ? weekForecast(shown, facts, facts) : new Map<string, never>();
  const program = programDays(facts, shown);
  return {
    week_start: days[0] ?? today,
    today,
    is_current: isCurrent,
    is_managed: isManaged,
    is_accepted: isAccepted(facts),
    setup: {
      is_done: setup.isSetUp,
      has_profile: setup.hasProfile,
      goal: setup.profile.goal,
      days_per_week: setup.profile.daysPerWeek,
      min_rest_days: setup.minRestDays,
    },
    lifting_from: liftingSource(facts),
    week_kind: facts.weekKind,
    days: days.map((day) => {
      const muscles = forecast.get(day);
      return {
        day,
        items: items.filter((item) => item.day === day),
        program_day: program.get(day) ?? null,
        did: didOf(actuals.find((actual) => actual.day === day)),
        forecast: muscles === undefined ? null : partsOf(muscles),
      };
    }),
    totals: totalsOf(facts, shown),
    missed_yesterday: missedYesterday(facts),
    proposals: isManaged ? [] : proposalsView(facts),
  };
}
