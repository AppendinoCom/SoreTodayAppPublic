import { POUNDS_PER_KILOGRAM } from '../loads/lifter-unit.js';
import type { PlannedSet } from '../plan/planned-sets.js';
import { isPercentSet, percentTip } from './percent-tips.js';
import type { SetTip } from './tip.js';
import { doneToday, tipFor, type TipContext } from './tip-context.js';
import { isWorking, rirOf } from './deload-week.js';

/** The set extensions: drop sets, partials, holds, myo-reps (the app's `extension_tips.dart`). */

/** What a drop set without a planned change drops by: a quarter of the working weight each time. */
const DEFAULT_DROP = 0.25;

const PERCENT = /^([+-]?\d+(?:[.,]\d+)?)\s*%$/;
const AMOUNT = /^([+-]\d+(?:[.,]\d+)?)\s*(kg|lbs?)?$/;
const numberOf = (text: string): number => Number(text.replaceAll(',', '.'));

/** A planned change (`-25%`, `-5`, `-5kg`, `-10lb`) applied to a weight; null when it is neither. */
export function changedWeight(change: unknown, weight: number): number | null {
  const text = typeof change === 'string' ? change.trim().toLowerCase() : '';
  const percent = PERCENT.exec(text)?.[1];
  if (percent !== undefined) return weight * (1 + numberOf(percent) / 100);
  const [, amount, unit] = AMOUNT.exec(text) ?? [];
  if (amount === undefined) return null;
  const inPounds = unit?.startsWith('lb') ?? false;
  return weight + (inPounds ? numberOf(amount) / POUNDS_PER_KILOGRAM : numberOf(amount));
}

const nextWeight = (set: PlannedSet, previous: number, working: number): number =>
  changedWeight(set['weightChange'], previous) ??
  (set.type === 'drop' ? previous - working * DEFAULT_DROP : previous);

/**
 * Each extension takes the weight of the set before it, changed as planned; one planned as a
 * percentage of the maximum goes by that. The chain starts at the last working set, as logged today
 * or else as suggested; an extension already logged passes on the weight really used. It goes to
 * failure unless the plan says otherwise.
 */
export function extensionTips(
  context: TipContext,
  working: readonly (SetTip | null)[],
): (SetTip | null)[] {
  const last = context.working.length - 1;
  const start = doneToday(context, 'working', last)?.weight ?? working[last]?.weight ?? null;
  const counts = new Map<string, number>();
  let weight = start;
  const tipOf = (set: PlannedSet, index: number): SetTip | null => {
    if (isPercentSet(set)) return percentTip(context, set, index);
    if (weight === null || start === null) return null;
    const changed = nextWeight(set, weight, start);
    return tipFor(set, index, 'derived', {
      ...{ weight: context.grid.nearest(changed), rir: rirOf(set) ?? 0 },
      ...{ baseWeight: start, factor: changed / start },
    });
  };
  return context.plan
    .filter((set) => set.type !== 'warmup' && !isWorking(set))
    .map((set) => {
      const index = counts.get(set.type) ?? 0;
      counts.set(set.type, index + 1);
      const tip = tipOf(set, index);
      if (tip !== null || isPercentSet(set))
        weight = doneToday(context, set.type, index)?.weight ?? tip?.weight ?? weight;
      return tip;
    });
}
