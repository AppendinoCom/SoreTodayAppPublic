import { percentLabel, percentOf } from '../loads/percent-target.js';
import type { PlannedSet } from '../plan/planned-sets.js';
import { easedPercentTip } from './readiness-tips.js';
import type { SetTip } from './tip.js';
import { percentWeight, tipFor, type TipContext } from './tip-context.js';

/**
 * Sets the plan gives as a percentage of a one-rep max (the app's `percent_tips.dart`). The
 * percentage is the plan's own progression: such a set goes at what it comes to, whatever its
 * history, a rule, a deload or today's sets would say, and a range starts at its lower end. On a
 * lighter Readiness day a working set without a target RIR is eased as any other.
 */

/** Null while the maximum is not known: the row still says the percentage. */
export function percentTip(context: TipContext, set: PlannedSet, index: number): SetTip | null {
  const percent = percentOf(set['percent']);
  const weight = percentWeight(context, set);
  if (percent === null || weight === null) return null;
  const tip = tipFor(set, index, 'percent', {
    ...{ weight, percent: percentLabel(percent), oneRepMax: context.max },
  });
  return set.type === 'working' ? easedPercentTip(context, index, tip) : tip;
}

export const isPercentSet = (set: PlannedSet): boolean => percentOf(set['percent']) !== null;

/** The tips of `sets`, with those of the sets planned as a percentage by it. */
export const withPercentTips = (
  context: TipContext,
  sets: readonly PlannedSet[],
  tips: readonly (SetTip | null)[],
): (SetTip | null)[] =>
  sets.map((set, index) =>
    isPercentSet(set) ? percentTip(context, set, index) : (tips[index] ?? null),
  );
