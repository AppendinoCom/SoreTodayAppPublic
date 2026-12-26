import type { PlannedSet } from '../plan/planned-sets.js';
import { isIncrease, type RuleStep } from '../progression/rule-step.js';
import { easedRuleReps, easedRuleTip, isHeldBack } from './readiness-tips.js';
import type { SetTip } from './tip.js';
import { tipFor, type TipContext } from './tip-context.js';

/**
 * The working sets of a slot that follows a progression rule: each takes what the rule asks for,
 * whatever was done earlier today; the rule judges the whole session afterwards. After a break, or
 * on a Readiness day, an increase is held back; a reset still applies. Greyskull's last set is as
 * many reps as possible.
 */
export const ruleTips = (context: TipContext, step: RuleStep): SetTip[] =>
  context.working.map((set, index) => {
    const isLast = index === context.working.length - 1;
    const tip = ruleTip(context, step, set, index, step.rule === 'greyskull' && isLast);
    return easedRuleTip(context, index, tip, step);
  });

function ruleTip(
  context: TipContext,
  step: RuleStep,
  set: PlannedSet,
  index: number,
  orMore: boolean,
): SetTip {
  const held = isHeldBack(context, step);
  const reached = { repsMin: step.reached, repsMax: step.reached };
  const reps = easedRuleReps(context, step) ?? (held && step.outcome === 'repsUp' ? reached : step);
  const reason = !held ? 'rule' : context.breakDays !== null ? 'afterBreak' : 'readinessHold';
  return tipFor(set, index, reason, {
    weight: held ? step.baseWeight : step.weight,
    ...{ repsMin: reps.repsMin, repsMax: reps.repsMax, baseWeight: step.baseWeight },
    seconds: held ? step.baseSeconds : step.seconds,
    ...{ orMore, rule: step },
  });
}

/** The weight the warm-ups count from: what the rule asks for, or last time's when it is held. */
export const ruleWarmupWeight = (step: RuleStep, held: boolean): number | null =>
  held && isIncrease(step.outcome) ? step.baseWeight : step.weight;
