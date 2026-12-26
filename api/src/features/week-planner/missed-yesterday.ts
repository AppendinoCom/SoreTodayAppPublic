import { localDay } from '../../engine/calendar/lifter-calendar.js';
import type { Position } from '../../engine/plan/run-position.js';
import { addDays, weekdayOf, weekStart } from '../../engine/plan/week-plan.js';
import { isRest } from '../../engine/week-planner/item.js';
import { statusOf } from '../../engine/week-planner/progress.js';
import type { FollowedProgram, WeekFacts } from './week-facts.js';
import { isAccepted, statusContext } from './week-plan.js';
import type { WeekPlanView } from './week-planner.schemas.js';

type Missed = WeekPlanView['missed_yesterday'];

/** The program's day of `day`, moved days as they were moved; null without one. */
function programDayOn(run: FollowedProgram, day: string, today: string): Position | null {
  const { calendar, scheduled, hasMoves } = run;
  if (hasMoves) {
    const dayId = weekStart(day) === weekStart(today) ? scheduled.get(day) : undefined;
    return dayId === undefined ? null : { weekNumber: calendar.week, dayId };
  }
  if (!calendar.hasSchedule) return null;
  const weekNumber = calendar.weekOf(day);
  const dayId = calendar.daysOf(weekNumber).get(weekdayOf(day));
  return dayId === undefined ? null : { weekNumber, dayId };
}

/** What the program, else the lifter's week of routines, had for a day nothing was trained on. */
function liftingOn({ lifting, today }: WeekFacts, day: string): Missed {
  const { run, routineDays, routines } = lifting;
  if (run !== null) {
    const at = run.isCycleDone ? null : programDayOn(run, day, today);
    if (at === null || !run.isOpen(at)) return [];
    const { programId } = run;
    const strength = { source: 'program' as const, programId, ...at };
    return [{ kind: 'strength', document: { title: run.dayOf(at)?.name ?? at.dayId, strength } }];
  }
  const id = routineDays.find((entry) => entry.day === day)?.routineId ?? null;
  if (id === null || !routines.has(id)) return [];
  return [{ kind: 'strength', document: { strength: { source: 'routine', routineId: id } } }];
}

/** What yesterday left undone, as the app's Today names it over what today holds. */
export function missedYesterday(facts: WeekFacts): Missed {
  const { today, calendar, workouts, stored, isCurrent } = facts;
  const yesterday = addDays(today, -1);
  const trained = new Set(workouts.map(({ startedAt }) => localDay(startedAt, calendar)));
  if (!isCurrent || trained.has(today)) return [];
  const context = statusContext(facts);
  const planned = stored
    .filter((item) => item.day === yesterday && !isRest(item))
    .filter((item) => statusOf(item, context) === 'missed')
    .map(({ kind, document }) => ({ kind, document }));
  const isLiftingPlanned = isAccepted(facts) || trained.has(yesterday);
  return isLiftingPlanned ? planned : [...liftingOn(facts, yesterday), ...planned];
}
