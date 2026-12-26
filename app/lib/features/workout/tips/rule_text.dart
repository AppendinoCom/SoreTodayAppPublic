import '../../../domain/progression/rule_step.dart';
import '../../../domain/settings/weight_unit.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'tip_text.dart';

/// Why a progression rule asks for what it does, in a few words:
/// `+2.5 kg: all sets hit 8`, `reset −10 %: missed reps`.
String ruleReason(AppLocalizations l10n, RuleStep step, WeightUnit unit) {
  final change = step.change;
  final stepLabel = change == null
      ? ''
      : weightLabel(change.abs(), unit, l10n.localeName);
  final reached = step.reached ?? 0;
  return switch (step.outcome) {
    RuleOutcome.up => l10n.ruleTipUp(stepLabel, reached),
    RuleOutcome.doubleUp => l10n.ruleTipDoubleUp(stepLabel, reached),
    RuleOutcome.climb => l10n.ruleTipClimb,
    RuleOutcome.hold => l10n.ruleTipHold(step.misses, step.missLimit ?? 0),
    RuleOutcome.reset => l10n.ruleTipReset(step.misses),
    RuleOutcome.repsUp => l10n.ruleTipRepsUp(reached),
    RuleOutcome.repsHold => l10n.ruleTipRepsHold(step.repsMin ?? 0),
    RuleOutcome.timeUp => l10n.ruleTipTimeUp(step.secondsChange ?? 0),
    RuleOutcome.timeHold => l10n.ruleTipTimeHold,
    RuleOutcome.timeReset => l10n.ruleTipTimeReset(step.misses),
  };
}
