import { plannedSetsOf, type PlannedSet } from '../plan/planned-sets.js';
import { isRecord, resolveProgramDay, type JsonRecord } from '../plan/program-day.js';
import { weekKindOf, weekKinds, type WeekKind } from '../plan/week-kind.js';
import { DELOAD_RIR } from '../workout/previous-values.js';

/** What the program says about the week a slot is trained in (the app's `WeekEffort`). */
export interface WeekEffort {
  /** Trained outside a program: no week says anything about it. */
  isOutside: boolean;
  /** The highest target RIR of the slot's working sets in the week before; null without one. */
  previousRir: number | null;
  kind: WeekKind;
  /** The lifter chose the kind, or the week's label names it; else a lighter week still reads as a deload. */
  isKindSet: boolean;
  /** The target RIR of each working set as the plan stores it, when the workout hides effort. */
  storedRirs: readonly (number | null)[];
}

/** Outside a program: nothing to compare with. */
export const NO_WEEK: WeekEffort = {
  isOutside: true,
  previousRir: null,
  kind: 'normal',
  isKindSet: false,
  storedRirs: [],
};

export const rirOf = (set: PlannedSet | undefined): number | null =>
  typeof set?.['rir'] === 'number' ? set['rir'] : null;

export const highest = (values: readonly (number | null)[]): number | null =>
  values.reduce(
    (high, value) => (value !== null && (high === null || value > high) ? value : high),
    null,
  );

export const isWorking = (set: PlannedSet): boolean => set.type === 'working';

/** The highest target RIR of the working sets; null when none has one. */
export const highestWorkingRir = (plan: readonly PlannedSet[]): number | null =>
  highest(plan.filter(isWorking).map(rirOf));

/**
 * Whether working sets that aim for at most `maxRir` are trained as a deload: the week is marked
 * one, or, where its kind was never set, the target is light and easier than the week before.
 */
export function isDeloadWeek(maxRir: number, week: WeekEffort): boolean {
  if (week.kind === 'deload') return true;
  if (week.isKindSet || maxRir < DELOAD_RIR) return false;
  return week.previousRir !== null && maxRir > week.previousRir;
}

/** What `program` as written says about a slot of a day in week `weekNumber`. */
export function weekEffortOf(
  program: JsonRecord,
  at: { weekNumber: number; dayId: string; slotId: string },
): WeekEffort {
  const weeks = Array.isArray(program['weeks']) ? (program['weeks'] as unknown[]) : [];
  const week = weeks[at.weekNumber - 1];
  const kind = weekKindOf(week);
  const isChosen = isRecord(week) && (weekKinds as readonly unknown[]).includes(week['kind']);
  const before =
    at.weekNumber <= 1 || at.weekNumber > weeks.length
      ? null
      : resolveProgramDay(program, at.weekNumber - 1, at.dayId);
  const slot = before?.slots.find(({ id }) => id === at.slotId);
  return {
    ...{ isOutside: false, storedRirs: [] },
    previousRir: slot === undefined ? null : highestWorkingRir(plannedSetsOf(slot)),
    kind,
    isKindSet: isChosen || kind !== 'normal',
  };
}
