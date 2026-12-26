import { localDay } from '../../engine/calendar/lifter-calendar.js';
import { availableModalities } from '../../engine/cardio/choice.js';
import { weekCardioTarget } from '../../engine/cardio/week.js';
import { muscleRecovery } from '../../engine/stats/recovery.js';
import { doneDays, hasLifted } from '../../engine/week-planner/actuals.js';
import {
  programCandidates,
  routineCandidates,
  smartCandidates,
} from '../../engine/week-planner/candidates.js';
import { cardioBudget } from '../../engine/week-planner/cardio-budget.js';
import { freshnessIn, isReplaced, weekForecast } from '../../engine/week-planner/forecast.js';
import { byDayAndOrder, isFixed, type PlanItem } from '../../engine/week-planner/item.js';
import { planWeek, type StrengthCandidate } from '../../engine/week-planner/plan-week.js';
import { programDaysAhead } from '../../engine/week-planner/program-ahead.js';
import type { StatusContext } from '../../engine/week-planner/progress.js';
import { rebalanceCardio } from '../../engine/week-planner/rebalance.js';
import type { FollowedProgram, WeekFacts } from './week-facts.js';

/** What the week holds: the lifter's own items, the accepted week and what the planner offers. */

/** Where the lifting of the week comes from. */
export type LiftingSource = 'program' | 'routines' | 'smart';

export function liftingSource({ lifting }: WeekFacts): LiftingSource {
  if (lifting.run !== null) return 'program';
  return lifting.routineDays.length > 0 ? 'routines' : 'smart';
}

/** The lifting the rest of the week should have. */
function strengthOf(facts: WeekFacts): StrengthCandidate[] {
  const { lifting, setup, actuals, today, infoOf } = facts;
  const musclesOf = (id: string) => infoOf(id)?.primaryMuscles ?? [];
  if (lifting.run !== null) return programCandidates(lifting.run, musclesOf);
  if (lifting.routineDays.length > 0)
    return routineCandidates(lifting.routineDays, lifting.routines, today, musclesOf);
  return smartCandidates(setup.profile, actuals.filter(hasLifted).length);
}

/** Whether the lifter accepted a plan for the week; their own activities alone are not one. */
export const isAccepted = ({ stored }: WeekFacts): boolean => stored.some((item) => !isFixed(item));

/** The planner's proposal from today on, around the lifter's own items still to come. */
function plannedRest(facts: WeekFacts): PlanItem[] {
  const { now, today, calendar, setup, weekKind, actuals, workouts, infoOf, cardio } = facts;
  const log = { workouts, infoOf, cardio, workoutIds: facts.workoutIds, calendar };
  // What was really done replaces the estimate of the lifter's own activity of that day.
  const fixed = facts.stored.filter((item) => isFixed(item) && !isReplaced(item, log));
  const { goal } = setup.profile;
  return planWeek({
    today,
    minRestDays: setup.minRestDays,
    done: doneDays(actuals, today),
    fixed,
    now: freshnessIn(muscleRecovery(workouts, infoOf, now)),
    forecast: new Map(
      [...weekForecast(fixed, log, { now, today })].map(([day, muscles]) => [
        day,
        freshnessIn(muscles),
      ]),
    ),
    strength: strengthOf(facts),
    cardio: cardioBudget({
      prefs: setup.cardio,
      goal,
      history: cardio,
      now,
      today,
      calendar,
      available: availableModalities(facts.equipment),
      weekKind,
    }),
  });
}

/**
 * The proposal with every item of the lifter's own: those done already and those of the days gone
 * are not planned around, but they are theirs and stay.
 */
export function proposedWeek(facts: WeekFacts): PlanItem[] {
  const proposed = plannedRest(facts);
  const has = new Set(proposed.map(({ id }) => id));
  return [...proposed, ...facts.stored.filter((item) => !has.has(item.id))].sort(byDayAndOrder);
}

/** The workouts of today, those without a set logged too. */
export const workoutsOfToday = ({ workouts, calendar, today }: WeekFacts) =>
  workouts.filter(({ startedAt }) => localDay(new Date(startedAt), calendar) === today);

/** The days of the followed program by calendar day; any workout of today moves them on. */
export function programAhead(run: FollowedProgram, facts: WeekFacts) {
  const hasTrained = workoutsOfToday(facts).length > 0;
  return programDaysAhead(run, { today: facts.today, hasTrained });
}

export const statusContext = ({ today, actuals, workoutIds }: WeekFacts): StatusContext => ({
  today,
  actuals,
  workoutIds,
});

export const cardioTargetOf = ({ setup, weekKind }: WeekFacts): number | null =>
  weekCardioTarget(setup.cardio, weekKind);

/** The accepted week, its cardio planned again around what really happened. */
export function acceptedWeek(facts: WeekFacts): PlanItem[] {
  const target = cardioTargetOf(facts);
  if (!facts.isCurrent || target === null) return facts.stored;
  const sessionMinutes = facts.setup.cardio.standalone.minutes;
  return rebalanceCardio(facts.stored, { minutes: target, sessionMinutes }, statusContext(facts));
}
