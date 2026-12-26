import { records, weekCount, type JsonRecord } from './program-day.js';
import type { Position, RunProgress } from './run-position.js';
import { addDays, weekdayOf, weekStart } from './week-plan.js';

/**
 * A run on the calendar (the app's `RunCalendar`; fixtures/run-calendar.json): which weekdays its
 * schedule trains, today and in the days to come.
 *
 * The weeks of a program may have a different number of days: a day whose exercises are all in
 * other weeks leaves its weekday free. So a weekday is asked together with the program week its
 * calendar week belongs to.
 */
export interface RunCalendar {
  /** Whether the program puts its days on weekdays at all; without it they come in sequence. */
  hasSchedule: boolean;
  /** The program week this calendar week belongs to: the last one begun in it, else the run's. */
  week: number;
  /** The program week the calendar week of another day belongs to. */
  weekOf(day: string): number;
  /** The day the whole schedule puts on each weekday. */
  schedule: ReadonlyMap<number, string>;
  /** The program's day on each weekday (1 is Monday) of a program week. */
  daysOf(week: number): ReadonlyMap<number, string>;
  /** The day up next, when it is today's: nothing was trained yet, or its workout is open. */
  todays(trainedToday: boolean): Position | null;
  /** The days to train in the `count` days after today, each with the program's day on it. */
  after(trainedToday: boolean, count: number): Map<string, Position>;
}

export interface RunOnCalendar {
  program: JsonRecord;
  progress: RunProgress;
  today: string;
  /** The lifter's calendar day of a moment. */
  dayOf: (moment: string) => string;
}

function scheduleOf(program: JsonRecord): Map<number, string> {
  return new Map(
    records(program['schedule']).flatMap(({ weekday, day }) =>
      typeof weekday === 'number' && typeof day === 'string' ? [[weekday, day] as const] : [],
    ),
  );
}

/** The last program week begun in the calendar week of `day`, finished or not. */
function weekOf({ program, progress, dayOf }: RunOnCalendar, day: string): number {
  const begun = new Map<number, string>();
  for (const { weekNumber, startedAt } of progress.workouts)
    if (weekNumber !== null && !begun.has(weekNumber)) begun.set(weekNumber, dayOf(startedAt));
  const here = [...begun].filter(([, first]) => weekStart(first) === weekStart(day));
  return here.at(-1)?.[0] ?? progress.next?.weekNumber ?? weekCount(program);
}

/** The days still to train after today's, in the program's order. */
function laterDays({ next, days, isOpen }: RunProgress, todays: Position | null): Position[] {
  if (next === null) return [];
  const from = days.findIndex((d) => d.weekNumber === next.weekNumber && d.dayId === next.dayId);
  // Days finished or skipped since are no longer to come.
  const later = from < 0 ? [] : days.slice(from + 1).filter(isOpen);
  return todays === null ? [next, ...later] : later;
}

export function runCalendar(run: RunOnCalendar): RunCalendar {
  const { program, progress, today } = run;
  const { next } = progress;
  const schedule = scheduleOf(program);
  const week = weekOf(run, today);

  /** A week with none of its days on the schedule keeps the weekdays of all the others. */
  function daysOf(number: number): Map<number, string> {
    const trained = new Set(
      progress.days.filter((d) => d.weekNumber === number).map(({ dayId }) => dayId),
    );
    const own = new Map([...schedule].filter(([, dayId]) => trained.has(dayId)));
    return own.size === 0 ? schedule : own;
  }

  function todays(trainedToday: boolean): Position | null {
    if (next === null) return null;
    if (progress.statusOf(next) === 'in_progress') return next;
    const isTrainingDay = schedule.size === 0 || daysOf(week).has(weekdayOf(today));
    return !trainedToday && isTrainingDay ? next : null;
  }

  function after(trainedToday: boolean, count: number): Map<string, Position> {
    const found = new Map<string, Position>();
    const first = todays(trainedToday);
    const pending = laterDays(progress, first);
    let at = first?.weekNumber ?? week;
    for (let offset = 1; schedule.size > 0 && offset <= count; offset += 1) {
      const day = addDays(today, offset);
      // A new calendar week goes on with what is left to train.
      if (weekdayOf(day) === 1) at = pending[0]?.weekNumber ?? at;
      if (!daysOf(at).has(weekdayOf(day))) continue;
      const position = pending.shift();
      if (position === undefined) break;
      found.set(day, position);
      at = position.weekNumber;
    }
    return found;
  }

  return {
    ...{ hasSchedule: schedule.size > 0, week, schedule, daysOf, todays, after },
    weekOf: (day) => weekOf(run, day),
  };
}
