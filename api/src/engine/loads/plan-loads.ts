import { plannedSetsOf } from '../plan/planned-sets.js';
import {
  programDays,
  resolveProgramDay,
  resolveRunDay,
  weekCount,
  type JsonRecord,
  type SlotChangeRef,
} from '../plan/program-day.js';
import type { LoadedExercise } from './gym-loads.js';
import { percentLoadOf } from './percent-load.js';
import { percentOf } from './percent-target.js';
import type { WeightGrid } from './weight-grid.js';

/** The percentages a plan asks for, and what they come to for the lifter. */

/** An exercise of a plan with the percentages written for it, as they are written. */
export interface PlannedPercents {
  exerciseId: string;
  /** The exercise whose one-rep max they count from, mostly the same. */
  maxOf: string;
  percents: string[];
}

export interface PlanLoad {
  exercise_id: string;
  max_of: string;
  one_rep_max_kg: number | null;
  loads: { percent: string; from_kg: number; to_kg: number }[];
}

/** The slots of every day of every week, with the lifter's changes of a cycle on top. */
export function programSlots(
  program: JsonRecord,
  changes: readonly SlotChangeRef[] = [],
  cycle = 1,
): JsonRecord[] {
  const weeks = Array.from({ length: weekCount(program) }, (_, index) => index + 1);
  return weeks.flatMap((weekNumber) =>
    programDays(program).flatMap((day) => {
      const dayId = String(day['id']);
      const planned = resolveProgramDay(program, weekNumber, dayId)?.slots ?? [];
      if (changes.length === 0) return planned;
      const changed = resolveRunDay(program, changes, { cycle, weekNumber, dayId })?.slots ?? [];
      return [...planned, ...changed];
    }),
  );
}

/** Each exercise once per maximum it counts from, in the order of the plan. */
export function plannedPercents(slots: readonly JsonRecord[]): PlannedPercents[] {
  const found = new Map<string, PlannedPercents>();
  for (const slot of slots) {
    const { exercise, percentOf: other } = slot;
    if (typeof exercise !== 'string') continue;
    const percents = plannedSetsOf(slot)
      .map((set) => set['percent'])
      .filter((percent): percent is string => typeof percent === 'string' && !!percentOf(percent));
    if (percents.length === 0) continue;
    const maxOf = typeof other === 'string' ? other : exercise;
    const key = JSON.stringify([exercise, maxOf]);
    const known = found.get(key)?.percents ?? [];
    found.set(key, {
      exerciseId: exercise,
      maxOf,
      percents: [...new Set([...known, ...percents])],
    });
  }
  return [...found.values()];
}

const rounded = (value: number, digits: number): number => Number(value.toFixed(digits));

/** What the percentages of one exercise come to; no weights where the maximum is not known. */
export function planLoadOf(
  { exerciseId, maxOf, percents }: PlannedPercents,
  max: number | null,
  exercise: LoadedExercise | undefined,
  gridOf: (exercise: LoadedExercise) => WeightGrid,
): PlanLoad {
  const lift = exercise ?? { name: '', equipment: [] };
  const grid = gridOf(lift);
  return {
    exercise_id: exerciseId,
    max_of: maxOf,
    one_rep_max_kg: max === null ? null : rounded(max, 2),
    loads: percents.flatMap((percent) => {
      const load = max === null ? null : percentLoadOf(percent, max, lift, grid);
      if (load === null) return [];
      return { percent, from_kg: rounded(load.from, 3), to_kg: rounded(load.to, 3) };
    }),
  };
}
