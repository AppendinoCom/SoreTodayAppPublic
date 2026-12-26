import '../../domain/progression/progression_rule.dart';
import '../../l10n/generated/app_localizations.dart';

/// The name of a progression rule.
String ruleName(AppLocalizations l10n, ProgressionRule rule) => switch (rule) {
  ProgressionRule.none => l10n.ruleNone,
  ProgressionRule.linear => l10n.ruleLinear,
  ProgressionRule.doubleProgression => l10n.ruleDouble,
  ProgressionRule.greyskull => l10n.ruleGreyskull,
  ProgressionRule.time => l10n.ruleTime,
};

/// What a progression rule does, in one line.
String ruleHelp(AppLocalizations l10n, ProgressionRule rule) => switch (rule) {
  ProgressionRule.none => l10n.ruleNoneHelp,
  ProgressionRule.linear => l10n.ruleLinearHelp,
  ProgressionRule.doubleProgression => l10n.ruleDoubleHelp,
  ProgressionRule.greyskull => l10n.ruleGreyskullHelp,
  ProgressionRule.time => l10n.ruleTimeHelp,
};
