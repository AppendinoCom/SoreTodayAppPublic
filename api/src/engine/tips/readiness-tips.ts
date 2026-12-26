import type { WeightGrid } from '../loads/weight-grid.js';
import { repRangeOf } from '../plan/rep-target.js';
import { isIncrease, isReset, type RuleStep } from '../progression/rule-step.js';
import type { SetTip } from './tip.js';
import { targetRirOf, tipFor, type TipContext } from './tip-context.js';

/**
 * A workout kept at last time's weights or made lighter for the day's Readiness (the app's
 * `readiness_tips.dart`): what would raise the weight, the reps or the time gives last time's
 * instead; on a lighter day a working set without a target RIR goes at about 95 % of it, and
 * today's sets may keep or lower a weight, never raise it. An easy week wins over all of this.
 */

const LOW_LOAD_SHARE = 0.95;
/** Under this share of the held weight the step is too coarse, and the weight is held. */
const LOW_LOAD_FLOOR = 0.9;

/** About 95 % of the held weight, as the grid has it. */
export function easedWeight(grid: WeightGrid, held: number): number {
  const eased = grid.nearest(held * LOW_LOAD_SHARE);
  return eased >= held || eased < held * LOW_LOAD_FLOOR - 1e-9 ? held : eased;
}

/** The tip at the eased weight when the day is lighter and the set has no target RIR. */
function lighterTip(context: TipContext, index: number, tip: SetTip): SetTip {
  if (context.ease !== 'lighter' || tip.weight === null) return tip;
  if (targetRirOf(context, index) !== null) return tip;
  const eased = easedWeight(context.grid, tip.weight);
  if (eased >= tip.weight) return tip;
  const range = repRangeOf(context.working[index]?.['reps']);
  return {
    ...tip,
    reason: 'readinessLighter',
    weight: eased,
    repsMin: range?.min ?? tip.repsMin,
    repsMax: range?.max ?? tip.repsMax,
    repsOff: null,
    factor: eased / tip.weight,
  };
}

/** The history tip of a working set on a Readiness day. */
export function easedHistoryTip(
  context: TipContext,
  index: number,
  tip: SetTip | null,
): SetTip | null {
  if (tip === null || !context.eased || tip.reason === 'historyDecrease') return tip;
  const { baseWeight, baseReps } = tip;
  const held =
    tip.reason === 'historyIncrease'
      ? tipFor(context.working[index]!, index, 'readinessHold', {
          ...{ weight: baseWeight, baseWeight, baseReps },
        })
      : tip;
  return lighterTip(context, index, held);
}

/** What today's sets say on a lighter day: a raise becomes the weight just done, for the top. */
export function easedSessionTip(context: TipContext, tip: SetTip | null): SetTip | null {
  if (tip === null || context.ease !== 'lighter') return tip;
  if (tip.reason !== 'sessionIncrease' && tip.reason !== 'sessionTopHit') return tip;
  const set = context.working[tip.index]!;
  const top = repRangeOf(set['reps'])?.max ?? null;
  const { baseWeight, baseReps } = tip;
  return tipFor(set, tip.index, 'aimHigher', {
    ...{ weight: baseWeight, repsMin: top, repsMax: top, baseWeight, baseReps },
  });
}

/** The tip of a working set by the plan's percentage, lighter where it has no target RIR. */
export const easedPercentTip = lighterTip;

/** Whether a progression rule's increase is held back today: after a break, or for Readiness. */
export const isHeldBack = (context: TipContext, step: RuleStep): boolean =>
  (context.breakDays !== null || context.eased) && isIncrease(step.outcome);

type Reps = Pick<SetTip, 'repsMin' | 'repsMax'>;
const both = (reps: number | null): Reps => ({ repsMin: reps, repsMax: reps });

/** The reps a rule tip aims for on a Readiness day; null leaves them as the rule has them. */
export function easedRuleReps(context: TipContext, step: RuleStep): Reps | null {
  if (!context.eased || context.breakDays !== null) return null;
  if (step.outcome === 'repsUp') return both(step.reached);
  if (isIncrease(step.outcome)) return both(null);
  if (step.outcome !== 'climb' || context.ease !== 'lighter' || step.repsMin === null) return null;
  const bottom = repRangeOf(context.working[0]?.['reps'])?.min ?? step.repsMin;
  return both(Math.max(bottom, step.repsMin - 1));
}

/** A rule tip made lighter where the set has no target RIR; a reset is lighter already. */
export const easedRuleTip = (
  context: TipContext,
  index: number,
  tip: SetTip,
  step: RuleStep,
): SetTip => (isReset(step.outcome) ? tip : lighterTip(context, index, tip));
