import { recentMax } from '../loads/percent-load.js';
import { percentOf } from '../loads/percent-target.js';
import type { WeightGrid } from '../loads/weight-grid.js';
import { plannedSetsOf } from '../plan/planned-sets.js';
import type { JsonRecord } from '../plan/program-day.js';
import { repRangeOf } from '../plan/rep-target.js';
import { percentWeight } from '../tips/tip-context.js';
import { isBodyweight } from './exercise-load.js';
import type { EarlierSession } from './previous-values.js';
import type { DoneSet, SheetExercise, SheetLine } from './sheet-types.js';

/** The sets of a workout planned as a percentage of a one-rep max (`percent_references.dart`). */

/** Whether any set is planned as a percentage; only a weight can be one. */
export const usesPercent = (slot: JsonRecord): boolean =>
  (slot['input'] ?? 'numeric') === 'numeric' &&
  plannedSetsOf(slot).some((set) => percentOf(set['percent']) !== null);

/**
 * Whose one-rep max the percentages of an exercise count from; null when its plan has none. One
 * standing in for the slot's own in this workout goes by its own maximum.
 */
export function percentMaxIdOf(
  sheet: Pick<SheetExercise, 'slot' | 'swapped' | 'exerciseId'>,
): string | null {
  const { slot, swapped, exerciseId } = sheet;
  if (slot === null || !usesPercent(slot)) return null;
  const other = slot['percentOf'];
  return swapped || typeof other !== 'string' ? exerciseId : other;
}

/** The maximum the percentages count from; null for a bodyweight exercise: only its added weight is logged. */
export const percentMaxOf = (
  equipment: readonly string[],
  past: { sessions: readonly EarlierSession[]; resetAt: string | null },
  now: Date,
): number | null => (isBodyweight(equipment) ? null : recentMax(past.sessions, past.resetAt, now));

/** The reps a set starts from: inside the plan's range last time's count held in it. */
function startReps(reps: unknown, last: number | null): number | null {
  const range = repRangeOf(reps);
  if (range === null) return last;
  return last === null ? range.min : Math.min(Math.max(last, range.min), range.max);
}

/**
 * What the plan asks for in a set it gives as a percentage: the weight, the lower end of a range,
 * with the plan's reps. An untyped tick then logs the plan, not last time. Null for other sets and
 * while the maximum is not known.
 */
export function plannedLoadOf(
  line: Pick<SheetLine, 'planned'>,
  by: { max: number | null; grid: WeightGrid },
  earlier: DoneSet | null,
): Pick<DoneSet, 'weight' | 'reps' | 'seconds'> | null {
  const weight = percentWeight(by, line.planned ?? undefined);
  if (weight === null) return null;
  const reps = startReps(line.planned?.['reps'], earlier?.reps ?? null);
  return { weight, reps, seconds: earlier?.seconds ?? null };
}
