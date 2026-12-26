import type { ProgramDocument, SlotDocument } from './model';
import { t } from '../text/text';

/**
 * What the weeks of a plan are called. One that takes ten days, not seven, is a cycle, and then a
 * run through the whole program is a run, not a cycle (the app's `planUnitOf`).
 */
export type PlanUnit = 'Week' | 'Cycle';

const WEEK = 7;

const isIn = ({ weeks }: SlotDocument, week: number) => !weeks || weeks.includes(week);

/**
 * How many calendar days one week of the plan takes where that is not seven: its cycle is longer
 * than a week, has its days of rest in it and is trained whole every time. The app's
 * `cycleDaysOf` (app/lib/domain/plan/day_range.dart).
 */
export function cycleDaysOf({ days, weeks }: Pick<ProgramDocument, 'days' | 'weeks'>) {
  const training = days.filter(({ slots }) => (slots?.length ?? 0) > 0);
  if (days.length <= WEEK || training.length === days.length) return null;
  const count = Math.max(weeks?.length ?? 0, 1);
  const isWhole = Array.from({ length: count }, (_, index) => index + 1).every((week) =>
    training.every(({ slots }) => slots?.some((slot) => isIn(slot, week))),
  );
  return isWhole ? days.length : null;
}

export const planUnitOf = (program: ProgramDocument | null | undefined): PlanUnit =>
  program && cycleDaysOf(program) !== null ? 'Cycle' : 'Week';

/** `Cycle 2` of a program through its weeks, `Run 2` where its weeks are cycles themselves. */
export const runName = (unit: PlanUnit, run: number): string =>
  t('{unit, select, Cycle{Run} other{Cycle}} {run}', { unit, run });

/** The same inside a sentence: `cycle 2`, `run 2`. */
export const lowerRunName = (unit: PlanUnit, run: number): string =>
  t('{unit, select, Cycle{run} other{cycle}} {run}', { unit, run });

/** `Week 3`, `Cycle 3`. */
export const weekName = (unit: PlanUnit, week: number): string =>
  t('{unit, select, Cycle{Cycle} other{Week}} {week}', { unit, week });

/** `week 3`, `cycle 3` inside a sentence. */
export const lowerWeekName = (unit: PlanUnit, week: number): string =>
  t('{unit, select, Cycle{cycle} other{week}} {week}', { unit, week });

/** `Weeks`, `Cycles`. */
export const unitsName = (unit: PlanUnit): string =>
  t('{unit, select, Cycle{Cycles} other{Weeks}}', { unit });

/** The unit inside a sentence, for a `select` in the message; it is not a text by itself. */
export const lowerUnit = (unit: PlanUnit): 'week' | 'cycle' =>
  unit === 'Cycle' ? 'cycle' : 'week';
