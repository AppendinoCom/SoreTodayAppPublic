import type { PlannedSet } from '../plan/planned-sets.js';
import type { JsonRecord } from '../plan/program-day.js';
import { nextRuleStep } from '../progression/next-step.js';
import type { ProgressionRule } from '../progression/progression-rule.js';
import type { RuleStep } from '../progression/rule-step.js';
import { plannedSetsOf } from '../plan/planned-sets.js';
import { withBodyweightTips } from './bodyweight-tips.js';
import { highestWorkingRir, isWorking } from './deload-week.js';
import { extensionTips } from './extension-tips.js';
import { ruleTips, ruleWarmupWeight } from './rule-tips.js';
import { isPercentSet, withPercentTips } from './percent-tips.js';
import { NO_TIPS, type SetTip, type SlotTips } from './tip.js';
import { tipContext, type TipsInput } from './tip-context.js';
import { warmupTips } from './warmup-tips.js';
import { workingTips } from './working-tips.js';

/**
 * What to put on the bar for each set of a slot, and why (the app's `suggestSets`, whose rules are
 * written out at the top of `app/lib/domain/tips/weight_tips.dart`; both read
 * `fixtures/weight-tips.json`). Pure: the clock, the history and the settings come in as arguments,
 * and a tip carries a reason and numbers, never a text.
 */
export function suggestSets(
  input: TipsInput & { rule: ProgressionRule; isBodyweight: boolean },
): SlotTips {
  const { rule, isBodyweight, ...facts } = input;
  const plain = tipContext(facts);
  // An exercise with a planned percentage follows that: it has no rule of its own.
  const hasRule = plain.easyWeek === null && !plain.working.some(isPercentSet);
  const step = hasRule ? nextRuleStep({ ...plain, rule }) : null;
  if (rule === 'time') return step === null ? NO_TIPS : timedTips(input, step);
  const isHeld = plain.breakDays !== null || plain.eased;
  const context = step === null ? plain : tipContext(facts, ruleWarmupWeight(step, isHeld));
  const weighted = step === null ? workingTips(context) : ruleTips(context, step);
  // A bodyweight exercise done with no added weight progresses by reps.
  const own = isBodyweight && step === null ? withBodyweightTips(context, weighted) : weighted;
  const working = withPercentTips(context, context.working, own);
  // On a Readiness day the warm-ups lead up to the weight kept or eased.
  const first = working[0]?.weight ?? null;
  const ramp = context.eased && first !== null ? tipContext(facts, first) : context;
  const warmups = withPercentTips(context, context.warmups, warmupTips(ramp, first));
  return {
    sets: inPlanOrder(input.plan, { warmups, working, rest: extensionTips(context, working) }),
    deloadRir: context.easyWeek === null ? null : highestWorkingRir(context.working),
    easyWeek: context.easyWeek,
    breakDays: context.breakDays,
  };
}

type Tips = readonly (SetTip | null)[];

function inPlanOrder(
  plan: readonly PlannedSet[],
  tips: { warmups: Tips; working: Tips; rest: Tips },
): (SetTip | null)[] {
  const [warmups, working, rest] = [tips.warmups, tips.working, tips.rest].map((of) => of.values());
  return plan.map((set) => {
    const from = set.type === 'warmup' ? warmups : isWorking(set) ? working : rest;
    return from?.next().value ?? null;
  });
}

/** An exercise logged by time has tips only for its working sets, from its rule. */
function timedTips(input: TipsInput, step: RuleStep): SlotTips {
  const context = tipContext(input);
  const working = ruleTips(context, step);
  return {
    ...NO_TIPS,
    sets: inPlanOrder(input.plan, { warmups: [], working, rest: [] }),
    breakDays: context.breakDays,
  };
}

const COMPOUND_REST_SECONDS = 120;

/**
 * Whether a slot counts as a compound lift: one that rests two minutes or more, by the plan's rest
 * text (`2-3 min`), or else by the rest of the first working set.
 */
export function isCompoundSlot(slot: JsonRecord): boolean {
  const note = typeof slot['restNote'] === 'string' ? slot['restNote'].toLowerCase() : '';
  const number = /(\d+(?:[.,]\d+)?)/.exec(note)?.[1];
  if (number !== undefined) {
    const rest = Number(number.replaceAll(',', '.'));
    const inSeconds = /\d\s*(s|sec|secs|seconds)\b/.test(note);
    return (inSeconds ? rest : rest * 60) >= COMPOUND_REST_SECONDS;
  }
  const rest = plannedSetsOf(slot).find(isWorking)?.['rest'];
  return typeof rest === 'number' && rest >= COMPOUND_REST_SECONDS;
}
