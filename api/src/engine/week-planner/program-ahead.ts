import type { RunCalendar } from '../plan/run-calendar.js';
import type { Position } from '../plan/run-position.js';
import { weekStart } from '../plan/week-plan.js';

/** Where the days of a followed program fall while nobody has planned the week. */
export interface ProgramAhead {
  calendar: RunCalendar;
  /** The program's days by calendar day (`programDaysOfWeek`); empty without a schedule. */
  scheduled: ReadonlyMap<string, string>;
  /** The lifter moved days of this week: each then stays the day it was moved as. */
  hasMoves: boolean;
  /** Neither finished nor skipped. */
  isOpen: (day: Position) => boolean;
  /** Every training day of the cycle lies behind the run. */
  isCycleDone: boolean;
}

/**
 * What the program has for the rest of the week (the app's `programView`): the day up next is
 * today's until something was trained; with a schedule the days follow each other on its weekdays.
 */
export function programDaysAhead(
  { calendar, scheduled, hasMoves, isOpen, isCycleDone }: ProgramAhead,
  { today, hasTrained }: { today: string; hasTrained: boolean },
): Map<string, Position> {
  if (isCycleDone) return new Map();
  const todays = calendar.todays(hasTrained);
  if (hasMoves && scheduled.size > 0) {
    const isBehind = hasTrained && todays === null;
    const days = [...scheduled]
      .filter(([day]) => day > today || (day === today && !isBehind))
      .map(([day, dayId]) => [day, { weekNumber: calendar.week, dayId }] as const);
    return new Map(days.filter(([, position]) => isOpen(position)));
  }
  const later = [...calendar.after(hasTrained, 6)].filter(
    ([day]) => weekStart(day) === weekStart(today),
  );
  return new Map([...(todays === null ? [] : [[today, todays] as const]), ...later]);
}
