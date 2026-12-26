import { programWeekKind, type WeekKind } from '../plan/week-kind.js';
import type { DoneSet } from './sheet-types.js';

/** Where in a program a workout stands. */
export interface ProgramPlace {
  programId: string;
  cycle: number | null;
  weekNumber: number;
  dayId: string | null;
}

/** An exercise in a workout started before this one. */
export interface TrainedEarlier {
  workoutId: string;
  startedAt: string;
  week: ProgramPlace | null;
  sets: readonly DoneSet[];
}

/** What the last working set of an exercise is held against. */
export interface WeekBefore {
  /** The last normal week before this one. */
  week: number;
  /** Its last working set with a weight on the same day, in kilograms. */
  weight: number;
  /** What this week is: an intro or a deload week is never read as a step back. */
  thisWeek: WeekKind;
}

/** An intro or a deload week in between is passed over. */
function lastNormalWeekBefore(program: unknown, weekNumber: number): number | null {
  for (let week = weekNumber - 1; week >= 1; week--)
    if (programWeekKind(program, week) === 'normal') return week;
  return null;
}

/**
 * The same day a week earlier, for the lifter's weekly progress (the app's `weeklyProgressOf`;
 * fixtures/weekly-progress.json). `earlier` has one exercise only, the earliest workout first; null
 * when it was not done with a weight on that day of this cycle.
 */
export function weekBeforeOf(
  now: ProgramPlace | null,
  program: unknown,
  earlier: readonly TrainedEarlier[],
): WeekBefore | null {
  if (now === null) return null;
  const compared = lastNormalWeekBefore(program, now.weekNumber);
  if (compared === null) return null;
  const sameDay = earlier.filter(
    ({ week }) =>
      week?.programId === now.programId &&
      week.cycle === now.cycle &&
      week.dayId === now.dayId &&
      week.weekNumber === compared,
  );
  const latest = sameDay.at(-1)?.workoutId;
  const last = sameDay
    .filter(({ workoutId }) => workoutId === latest)
    .flatMap(({ sets }) => sets)
    .filter(({ type, weight }) => type === 'working' && (weight ?? 0) > 0)
    .reduce<DoneSet | null>((a, b) => (a === null || b.index > a.index ? b : a), null);
  if (last?.weight == null) return null;
  return {
    week: compared,
    weight: last.weight,
    thisWeek: programWeekKind(program, now.weekNumber),
  };
}
