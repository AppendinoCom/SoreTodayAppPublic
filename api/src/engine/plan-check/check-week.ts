import { isInWeek, programDays, records, resolveProgramDay } from '../plan/program-day.js';
import type { JsonRecord } from '../plan/program-day.js';
import { scheduleOfWeek } from '../plan/days-per-week.js';
import { isTestWeek, programWeekKind, type WeekKind } from '../plan/week-kind.js';

/** The week the checks look at (`app/lib/domain/analysis/plan_week.dart`). */

/** A training day as it reads in the week. */
export interface CheckDay {
  /** The program day's id, or the weekday (`1` to `7`) of a week of routines. */
  id: string;
  name: string;
  slots: JsonRecord[];
  /** Its calendar day within the week, from 0. */
  position: number;
}

export interface CheckWeek {
  /** The training days in calendar order; rest days are left out. */
  days: CheckDay[];
  /** The calendar days it covers: seven, or a cycle of another length. */
  spanDays: number;
  /** The program week (from 1); null outside a program and in one without weeks. */
  weekNumber: number | null;
  kind: WeekKind;
  /**
   * It is there to test the maxima: a few heavy singles, and too little of everything else to be
   * graded as a week of training.
   */
  isTest: boolean;
  /** A routine or a day on its own: nothing that needs a week is graded. */
  isSession: boolean;
}

/** What one of its days counts per seven days. */
export const perWeek = (week: CheckWeek): number => 7 / week.spanDays;

/** Less is the point of it, so too little is no mistake. */
export const isLighterWeek = (week: CheckWeek): boolean => week.kind !== 'normal' || week.isTest;

export const isEmptyWeek = (week: CheckWeek): boolean => week.days.length === 0;

const slotsOf = (routine: JsonRecord): JsonRecord[] => records(routine['slots']);
const nameOf = (routine: JsonRecord): string => String(routine['name'] ?? '');

interface Placed {
  dayId: string;
  position: number;
}

/** The days on the calendar their schedule gives them; without one they fill a week evenly. */
function placedDays(program: JsonRecord, weekNumber: number): { span: number; placed: Placed[] } {
  const days = programDays(program);
  const trained = new Set(
    days
      .filter((day) => slotsOf(day).some((slot) => isInWeek(slot, weekNumber)))
      .map((day) => day['id']),
  );
  const schedule = scheduleOfWeek(program, trained);
  if (schedule.some((entry) => typeof entry['day'] === 'string')) {
    const known = new Set(days.map((day) => day['id']));
    return {
      span: schedule.length,
      placed: schedule.flatMap((entry, position) =>
        known.has(entry['day']) ? [{ dayId: String(entry['day']), position }] : [],
      ),
    };
  }
  const count = days.length;
  return {
    span: Math.max(7, count),
    placed: days.map((day, index) => ({
      dayId: String(day['id']),
      position: count < 7 ? Math.floor((index * 7) / count) : index,
    })),
  };
}

/** Week `weekNumber` (from 1) of a program, each day resolved for it. */
export function weekOfProgram(program: JsonRecord, weekNumber: number): CheckWeek {
  const { span, placed } = placedDays(program, weekNumber);
  return {
    weekNumber: records(program['weeks']).length === 0 ? null : weekNumber,
    kind: programWeekKind(program, weekNumber),
    isTest: isTestWeek(records(program['weeks'])[weekNumber - 1]),
    spanDays: span,
    isSession: false,
    days: placed.flatMap(({ dayId, position }) => {
      const day = resolveProgramDay(program, weekNumber, dayId);
      return day === null || day.slots.length === 0
        ? []
        : [{ id: dayId, name: day.name, slots: day.slots, position }];
    }),
  };
}

const ONE_WEEK = { spanDays: 7, weekNumber: null, kind: 'normal', isTest: false } as const;

/** The lifter's standing week: the routine of each weekday (1 is Monday). */
export function weekOfRoutines(byWeekday: ReadonlyMap<number, JsonRecord>): CheckWeek {
  return {
    ...ONE_WEEK,
    isSession: false,
    days: [1, 2, 3, 4, 5, 6, 7].flatMap((weekday) => {
      const routine = byWeekday.get(weekday);
      if (routine === undefined || slotsOf(routine).length === 0) return [];
      const day = { id: String(weekday), name: nameOf(routine), slots: slotsOf(routine) };
      return [{ ...day, position: weekday - 1 }];
    }),
  };
}

/** One routine on its own. */
export function sessionOf(routine: JsonRecord): CheckWeek {
  const slots = slotsOf(routine);
  const day = { id: String(routine['id'] ?? ''), name: nameOf(routine), slots, position: 0 };
  return { ...ONE_WEEK, isSession: true, days: slots.length === 0 ? [] : [day] };
}
