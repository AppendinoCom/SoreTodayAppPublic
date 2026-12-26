import '../model/planned_set.dart';
import '../progression/progression_rule.dart';
import '../progression/rule_step.dart';
import 'readiness_tips.dart';
import 'tip.dart';
import 'tip_context.dart';

/// The tips of the working sets when the slot follows a progression rule:
/// every working set takes what the rule asks for, whatever was done
/// earlier today; the rule judges the whole session afterwards.
///
/// After a break an increase is held back: the weight (reps, time) of last
/// time again, reason [TipReason.afterBreak]. On a Readiness day as well,
/// reason [TipReason.readinessHold] (rule 4a, see `readiness_tips.dart`).
/// A reset still applies.
///
/// Greyskull's last working set is as many reps as possible
/// ([SetTip.orMore]).
List<SetTip?> ruleTips(TipContext context, RuleStep step) {
  final working = context.working;
  final heldBack = ruleHeldBack(context, step);
  final greyskull = step.rule == ProgressionRule.greyskull;
  return [
    for (final (index, set) in working.indexed)
      _tip(
        context,
        set,
        index,
        step,
        heldBack: heldBack,
        orMore: greyskull && index == working.length - 1,
      ),
  ];
}

SetTip _tip(
  TipContext context,
  PlannedSet set,
  int index,
  RuleStep step, {
  required bool heldBack,
  required bool orMore,
}) {
  final repsBack = heldBack && step.outcome == RuleOutcome.repsUp;
  final eased = easedRuleReps(context, step);
  final reps = eased != null
      ? eased.min
      : repsBack
      ? step.reached
      : step.repsMin;
  final repsMax = eased != null
      ? eased.max
      : repsBack
      ? step.reached
      : step.repsMax;
  final tip = SetTip(
    type: SetType.working,
    index: index,
    reason: !heldBack
        ? TipReason.rule
        : context.breakDays != null
        ? TipReason.afterBreak
        : TipReason.readinessHold,
    weight: heldBack ? step.baseWeight : step.weight,
    repsMin: reps ?? set.reps?.min,
    repsMax: repsMax ?? set.reps?.max,
    rir: set.rir,
    baseWeight: step.baseWeight,
    seconds: heldBack ? step.baseSeconds : step.seconds,
    orMore: orMore,
    rule: step,
  );
  return easedRuleTip(context, index, tip, step);
}

/// The weight the warm-ups count from under [step]: what the rule asks
/// for, or after a break (or on a Readiness day, [held]) the weight of
/// last time.
double? ruleWarmupWeight(RuleStep step, {required bool held}) =>
    held && step.outcome.isIncrease ? step.baseWeight : step.weight;
