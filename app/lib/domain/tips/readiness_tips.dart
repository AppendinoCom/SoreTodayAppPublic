import '../progression/rule_step.dart';
import '../wellness/readiness_plan_rules.dart';
import '../wellness/workout_readiness.dart';
import 'tip.dart';
import 'tip_context.dart';
import 'weight_grid.dart';

/// Rule 4a of the tips (docs/wellness/READINESS_PLAN.md §11.4.2): a
/// workout kept at last time's weights ([ReadinessEase.hold]) or made
/// lighter ([ReadinessEase.lighter]) for the day's Readiness.
///
/// - A history tip (rule 7) or a rule tip (rule 10) that would raise the
///   weight, the reps or the time gives last time's instead, reason
///   [TipReason.readinessHold].
/// - Lighter: a working set without a target RIR gets about 95 % of the
///   held weight ([easedWeight]), reason [TipReason.readinessLighter].
/// - What the lifter does today (rule 6) still counts on a hold day; on a
///   lighter day it may keep or lower a weight, never raise it.
///
/// A deload and an intro week win over all of this, and after a break the
/// increase is held already: lighter adds only its own parts.

/// The weight a lighter working set without a RIR target goes at, from
/// the [held] weight: the grid weight nearest to
/// [ReadinessPlanRules.lowLoadShare] of it, never above it. When that is
/// [held] itself, or under [ReadinessPlanRules.lowLoadFloor] of it, the
/// weight is held. 100 kg → 95 kg; 60 kg → 57.5 kg; a 20 kg dumbbell on
/// 2.5 kg steps stays 20 kg.
double easedWeight(WeightGrid grid, double held) {
  final eased = grid.nearest(held * ReadinessPlanRules.lowLoadShare);
  if (eased >= held) return held;
  if (eased < held * ReadinessPlanRules.lowLoadFloor - 1e-9) return held;
  return eased;
}

/// The history tip [tip] of working set [index] on a Readiness day.
SetTip? easedHistoryTip(TipContext context, int index, SetTip? tip) {
  if (tip == null || !context.eased) return tip;
  final set = context.working[index];
  final held = tip.reason == TipReason.historyIncrease
      ? context.tip(
          set,
          index,
          TipReason.readinessHold,
          weight: tip.baseWeight,
          baseWeight: tip.baseWeight,
          baseReps: tip.baseReps,
        )
      : tip;
  if (tip.reason == TipReason.historyDecrease) return held;
  return _lighter(context, index, held) ?? held;
}

/// The tip [tip] from today's sets (rule 6) on a Readiness day: on a
/// lighter day a tip that raises the weight becomes *aim higher* at the
/// weight just done.
SetTip? easedSessionTip(TipContext context, SetTip? tip) {
  if (tip == null || context.ease != ReadinessEase.lighter) return tip;
  if (tip.reason != TipReason.sessionIncrease &&
      tip.reason != TipReason.sessionTopHit) {
    return tip;
  }
  final set = context.working[tip.index];
  final top = set.reps?.max;
  return context.tip(
    set,
    tip.index,
    TipReason.aimHigher,
    weight: tip.baseWeight,
    repsMin: top,
    repsMax: top,
    baseWeight: tip.baseWeight,
    baseReps: tip.baseReps,
  );
}

/// Whether a progression rule's increase is held back today: after a
/// break, or on a Readiness day.
bool ruleHeldBack(TipContext context, RuleStep step) =>
    (context.breakDays != null || context.eased) && step.outcome.isIncrease;

/// The reps a rule tip aims for on a Readiness day, or `null` to leave
/// them as [ruleTips] has them: an increase held keeps the plan's range
/// (reps: the reps reached last time); a lighter day's *one more rep*
/// (`climb`) is last time's reps.
({int? min, int? max})? easedRuleReps(TipContext context, RuleStep step) {
  if (!context.eased || context.breakDays != null) return null;
  if (step.outcome == RuleOutcome.repsUp) {
    return (min: step.reached, max: step.reached);
  }
  if (step.outcome.isIncrease) return (min: null, max: null);
  final aim = step.repsMin;
  if (step.outcome == RuleOutcome.climb &&
      context.ease == ReadinessEase.lighter &&
      aim != null) {
    final bottom = context.working.first.reps?.min ?? aim;
    final last = aim - 1 < bottom ? bottom : aim - 1;
    return (min: last, max: last);
  }
  return null;
}

/// A rule tip [tip] of working set [index] made lighter where the set has
/// no target RIR; a reset is lighter already.
SetTip easedRuleTip(TipContext context, int index, SetTip tip, RuleStep step) {
  if (step.outcome.isReset) return tip;
  return _lighter(context, index, tip) ?? tip;
}

/// The tip [tip] of working set [index] by the plan's percentage, made
/// lighter where the set has no target RIR.
SetTip easedPercentTip(TipContext context, int index, SetTip tip) =>
    _lighter(context, index, tip) ?? tip;

/// [tip] at the eased weight when the day is lighter and the set has no
/// target RIR; `null` when nothing changes.
SetTip? _lighter(TipContext context, int index, SetTip tip) {
  final weight = tip.weight;
  if (context.ease != ReadinessEase.lighter || weight == null) return null;
  if (context.targetRirOf(index) != null) return null;
  final eased = easedWeight(context.grid, weight);
  if (eased >= weight) return null;
  final set = context.working[index];
  return SetTip(
    type: tip.type,
    index: index,
    reason: TipReason.readinessLighter,
    weight: eased,
    repsMin: set.reps?.min ?? tip.repsMin,
    repsMax: set.reps?.max ?? tip.repsMax,
    rir: tip.rir,
    baseWeight: tip.baseWeight,
    baseReps: tip.baseReps,
    factor: eased / weight,
    seconds: tip.seconds,
    orMore: tip.orMore,
    rule: tip.rule,
    percent: tip.percent,
    oneRepMax: tip.oneRepMax,
  );
}
