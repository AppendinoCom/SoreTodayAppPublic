import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/week-progress.json' with { type: 'json' };
import { infosOf, logOf, type CaseWorkout } from '../../testing/shared-log.js';
import { localDay, UTC_CALENDAR } from '../../engine/calendar/lifter-calendar.js';
import { cardioActivities } from '../../engine/cardio/log.js';
import { resolveProgramDay, type JsonRecord } from '../../engine/plan/program-day.js';
import { runCalendar } from '../../engine/plan/run-calendar.js';
import { runProgress } from '../../engine/plan/run-position.js';
import { programWeekKind } from '../../engine/plan/week-kind.js';
import {
  addDays,
  canMoveDay,
  weekSchedule,
  weekStart,
  type DayMove,
} from '../../engine/plan/week-plan.js';
import { REGIONS } from '../../engine/stats/muscles.js';
import { doneDays, weekActuals } from '../../engine/week-planner/actuals.js';
import {
  programCandidates,
  programDaysOfWeek,
  routineCandidates,
  type WeekRoutine,
} from '../../engine/week-planner/candidates.js';
import { partsOf, weekForecast } from '../../engine/week-planner/forecast.js';
import { lighterFor, lighterRemovals } from '../../engine/week-planner/lighter-day.js';
import { minutesOf, type PlanItem } from '../../engine/week-planner/item.js';
import type { StrengthCandidate } from '../../engine/week-planner/plan-week.js';
import { statusOf, weekTotals } from '../../engine/week-planner/progress.js';
import { proposalsFor } from '../../engine/week-planner/proposals.js';
import { rebalanceCardio } from '../../engine/week-planner/rebalance.js';
import { loadOfSlots, type StrengthLoad } from '../../engine/week-planner/strength-load.js';

/** The cases the app reads too; its results are the ones to meet. */

const infoOf = infosOf(shared.exercises);
const musclesOf = (id: string) => infoOf(id)?.primaryMuscles ?? [];

const written = ({ regions, legHeavy }: StrengthLoad) => ({
  regions: REGIONS.filter((region) => regions.has(region)),
  leg_heavy: legHeavy,
});
const candidate = (item: StrengthCandidate) => ({ ...item, load: written(item.load) });

/** The log of a case in UTC: its moments are the lifter's local time. */
const logIn = (workouts: readonly unknown[]) =>
  logOf(
    (workouts as CaseWorkout[]).map((workout) => ({
      ...workout,
      startedAt: `${workout.startedAt}Z`,
    })),
  );

function weekOf(json: (typeof shared.weeks)[number]) {
  const workouts = logIn(json.workouts);
  const now = new Date(`${json.now}Z`);
  const calendar = UTC_CALENDAR;
  const today = localDay(now, calendar);
  const cardio = cardioActivities(
    workouts.flatMap(({ id, startedAt, plan, exercises }) =>
      exercises.map((exercise) => ({ ...exercise, workoutId: id, startedAt, plan })),
    ),
    infoOf,
  );
  const isByDistance = (id: string) => infoOf(id)?.inputMode === 'distance';
  const actuals = weekActuals(today, { workouts, cardio, musclesOf, isByDistance, calendar });
  const workoutIds = new Set(workouts.map(({ id }) => id));
  const items = json.items as unknown as PlanItem[];
  const context = { today, actuals, workoutIds };
  const shown =
    json.target === null
      ? items
      : rebalanceCardio(
          items,
          { minutes: json.target, sessionMinutes: json.session_minutes },
          context,
        );
  const forecast = weekForecast(
    items,
    { workouts, infoOf, cardio, workoutIds, calendar },
    { now, today },
  );
  return { items, shown, context, actuals, forecast, today };
}

describe('a planned week against the log', () => {
  it.each(shared.weeks)('$name', (json) => {
    const { items, shown, context, actuals, forecast, today } = weekOf(json);
    expect({
      status: Object.fromEntries(items.map((item) => [item.id, statusOf(item, context)])),
      shown: Object.fromEntries(
        shown.flatMap((item, i) =>
          minutesOf(item) === minutesOf(items[i] ?? item) ? [] : [[item.id, minutesOf(item)]],
        ),
      ),
      totals: weekTotals(shown, actuals, json.target),
      done: doneDays(actuals, addDays(weekStart(today), 6)).map((done) => ({
        day: done.day,
        strength: done.strength === null ? null : written(done.strength),
        cardio: done.cardioCount,
        hard: done.hardCardio,
      })),
      forecast: Object.fromEntries(
        [...forecast].map(([day, muscles]) => {
          const { legs, upper } = partsOf(muscles);
          return [day, `${legs}, ${upper}`];
        }),
      ),
    }).toEqual(json.expected);
  });
});

/** The run after the days named `week/day` were finished, one after another. */
function runOf(program: JsonRecord, finished: readonly string[]) {
  const workouts = finished.map((at, i) => ({
    id: at,
    programId: 'p',
    cycle: 1,
    weekNumber: Number(at.split('/')[0]),
    dayId: at.split('/')[1] ?? '',
    startedAt: new Date(Date.UTC(2026, 10, 1 + i)).toISOString(),
    completedAt: new Date(Date.UTC(2026, 10, 1 + i, 1)).toISOString(),
  }));
  const state = { programId: 'p', cycle: 1, pointer: null, skipped: [] };
  return runProgress(program, [], state, workouts);
}

/** The calendar of the run after some of its days, moments in UTC. */
const calendarOf = (program: JsonRecord, finished: readonly string[], today: string) =>
  runCalendar({
    ...{ program, progress: runOf(program, finished), today },
    dayOf: (moment) => moment.slice(0, 10),
  });

function candidatesOf(json: (typeof shared.candidates)[number]) {
  const program: JsonRecord = {
    ...shared.program,
    ...('schedule' in json ? { schedule: json.schedule } : {}),
  };
  const run = runOf(program, json.finished);
  const weekNumber = run.next?.weekNumber ?? shared.program.weeks.length;
  const calendar = calendarOf(program, json.finished, json.today);
  const moves = json.moves as DayMove[];
  return programCandidates(
    {
      programId: 'p',
      weekNumber,
      kind: programWeekKind(program, weekNumber),
      open: run.days.filter((day) => day.weekNumber === weekNumber && !run.isCompleted(day)),
      dayOf: (day) => resolveProgramDay(program, day.weekNumber, day.dayId),
      calendar,
      scheduled: programDaysOfWeek(calendar, moves, json.today),
      hasMoves: moves.length > 0,
    },
    musclesOf,
  );
}

describe('the sessions a week should have', () => {
  it.each(shared.candidates)('$name', (json) => {
    expect(candidatesOf(json).map(candidate)).toEqual(json.expected);
  });

  it.each(shared.routine_weeks)('$name', ({ today, by_weekday, moves, expected }) => {
    const byWeekday = new Map(Object.entries(by_weekday).map(([day, id]) => [Number(day), id]));
    const routines = new Map<string, WeekRoutine>(
      shared.program.days.map((day) => [day.id, day as unknown as WeekRoutine]),
    );
    const week = weekSchedule(byWeekday, moves, today);
    const monday = weekStart(today);
    expect({
      days: week.map(({ day, routineId, movedFrom, movedTo }) => ({
        day,
        routine_id: routineId,
        moved_from: movedFrom,
        moved_to: movedTo,
      })),
      may_move_to: week.map(({ day }) => day).filter((day) => canMoveDay(monday, day, today)),
      candidates: routineCandidates(week, routines, today, musclesOf).map(candidate),
    }).toEqual(expected);
  });
});

describe('what an activity that matters proposes', () => {
  it.each(shared.proposals)('$name', ({ today, trained, activities, expected }) => {
    const program: JsonRecord = { ...shared.program, schedule: shared.schedule };
    const calendar = calendarOf(program, [], today);
    const slots = [...programDaysOfWeek(calendar, [], today)].map(([day, dayId]) => {
      const plan = resolveProgramDay(program, 1, dayId);
      return {
        day,
        dayId,
        title: plan?.name ?? '',
        load: loadOfSlots(plan?.slots ?? [], musclesOf),
        isTrained: (trained as string[]).includes(dayId),
      };
    });
    const offered = proposalsFor({ today, slots, activities: activities as unknown as PlanItem[] });
    expect(
      offered.map(({ kind, activity, slot, part, swapWith, other, share }) => ({
        kind,
        activity: activity.id,
        day: slot.day,
        title: slot.title,
        part,
        swap_with: swapWith,
        other: other?.title ?? null,
        share,
      })),
    ).toEqual(expected);
  });
});

describe('a program day made lighter', () => {
  it.each(shared.lighter)('$name', ({ activity, day, program_day, expected }) => {
    const lighter = lighterFor(activity as unknown as PlanItem, day);
    const slots = resolveProgramDay(shared.program, 1, program_day)?.slots ?? [];
    const removals = lighter && lighterRemovals(slots, musclesOf, lighter);
    expect(
      removals?.map(({ slot_id, exercise_id, removed }) => ({
        ...{ slot: slot_id, exercise: exercise_id, removed },
      })) ?? null,
    ).toEqual(expected);
  });
});
