import type { DoneSet } from './sheet-types.js';

/** More reps than this on a set with a weight is a typo or a test entry (`999 kg × 999`). */
const MAX_WEIGHTED_REPS = 100;
/** This many times the lifter's usual weight or reps stands apart from everything else. */
const OUTLIER_FACTOR = 3;
/** A burnout set of up to this many reps is real, whatever the usual sets are. */
const PLAIN_REPS = 30;
/** With fewer other sets than this the lifter's usual is not known yet. */
const MIN_PEERS = 3;

function median(values: readonly number[]): number | null {
  if (values.length <= MIN_PEERS) return null;
  const sorted = [...values].sort((a, b) => a - b);
  const middle = Math.floor(sorted.length / 2);
  return sorted.length % 2 === 1 ? sorted[middle]! : (sorted[middle - 1]! + sorted[middle]!) / 2;
}

function usualByType(sets: readonly DoneSet[], field: 'weight' | 'reps') {
  const values = new Map<string, number[]>();
  for (const set of sets) {
    const value = set[field] ?? 0;
    if (value > 0) values.set(set.type, [...(values.get(set.type) ?? []), value]);
  }
  return new Map([...values].map(([type, all]) => [type, median(all)]));
}

/**
 * Tells the sets a lifter could have done from the ones they could not (the app's
 * `withoutOutliers`), judged against all `sets` of the exercise of the same kind. It only keeps
 * such a set from being suggested; the log stays as it is.
 */
export function plausibleAmong(sets: readonly DoneSet[]): (set: DoneSet) => boolean {
  const weights = usualByType(sets, 'weight');
  const counts = usualByType(sets, 'reps');
  return (set) => {
    const weight = set.weight ?? 0;
    const reps = set.reps ?? 0;
    if (weight > 0 && reps > MAX_WEIGHTED_REPS) return false;
    const usualWeight = weights.get(set.type) ?? null;
    if (weight > 0 && usualWeight !== null && weight > usualWeight * OUTLIER_FACTOR) return false;
    const usualReps = counts.get(set.type) ?? null;
    return reps <= PLAIN_REPS || usualReps === null || reps <= usualReps * OUTLIER_FACTOR;
  };
}
