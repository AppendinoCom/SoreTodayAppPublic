import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/analysis/plan_analysis.dart';
import '../../../domain/profile/training_profile.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/formatting.dart';
import '../../common/sentence_case.dart';
import '../../common/stats/muscle_labels.dart';
import '../plan_text.dart';
import 'analysis_subject.dart';

/// How a plan check words its numbers and findings, in the lifter's
/// language.
class AnalysisWords {
  AnalysisWords(this.l10n, this.check);

  final AppLocalizations l10n;
  final PlanCheck check;

  String get _locale => l10n.localeName;

  /// `9.5` as the locale writes it: whole or halves.
  String number(double value) => formatNumber((value * 2).round() / 2, _locale);

  /// A ratio such as `0.8`, at most one decimal.
  String ratio(double value) =>
      formatNumber((value * 10).round() / 10, _locale);

  String sets(double value) {
    final rounded = (value * 2).round() / 2;
    return l10n.anSets(rounded, formatNumber(rounded, _locale));
  }

  /// A number and its sets as they are said beside [band] ([besideBand]).
  String numberBeside(double value, Band? band) =>
      formatNumber(besideBand(value, band), _locale);

  String setsBeside(double value, Band? band) =>
      l10n.anSets(besideBand(value, band), numberBeside(value, band));

  String days(double value) {
    final rounded = (value * 2).round() / 2;
    return l10n.anDays(rounded, formatNumber(rounded, _locale));
  }

  String minutes(num value) => l10n.anMinutes('${value.round()}');

  String percent(double share) => '${(share * 100).round()}';

  String muscle(String name) => muscleLabel(l10n, name);

  String day(Finding finding, String dayId) =>
      l10n.plan(check.dayNameOf(finding, dayId));

  String checkName(CheckKind kind) => switch (kind) {
    CheckKind.keyLift => l10n.anCheckKeyLift,
    CheckKind.muscleVolume => l10n.anCheckMuscleVolume,
    CheckKind.muscleFrequency => l10n.anCheckMuscleFrequency,
    CheckKind.movementPatterns => l10n.anCheckMovementPatterns,
    CheckKind.pushPullBalance => l10n.anCheckPushPull,
    CheckKind.quadHingeBalance => l10n.anCheckQuadHinge,
    CheckKind.repRangeMix => l10n.anCheckRepRange,
    CheckKind.backToBack => l10n.anCheckBackToBack,
    CheckKind.sessionMuscleSets => l10n.anCheckSessionMuscle,
    CheckKind.sessionWorkload => l10n.anCheckSessionWorkload,
    CheckKind.sessionTime => l10n.anCheckSessionTime,
    CheckKind.progression => l10n.anCheckProgression,
    CheckKind.deload => l10n.anCheckDeload,
    CheckKind.effortTargets => l10n.anCheckEffort,
  };

  String status(CheckStatus status) => switch (status) {
    CheckStatus.onTarget => l10n.anStatusOnTarget,
    CheckStatus.worthALook => l10n.anStatusWorthALook,
    CheckStatus.holdingBack => l10n.anStatusHoldingBack,
  };

  String pattern(MovementPattern pattern) => switch (pattern) {
    MovementPattern.squat => l10n.anPatternSquat,
    MovementPattern.hinge => l10n.anPatternHinge,
    MovementPattern.horizontalPush => l10n.anPatternHorizontalPush,
    MovementPattern.verticalPush => l10n.anPatternVerticalPush,
    MovementPattern.horizontalPull => l10n.anPatternHorizontalPull,
    MovementPattern.verticalPull => l10n.anPatternVerticalPull,
  };

  String lift(KeyLift lift) => switch (lift) {
    KeyLift.squat => l10n.anLiftSquat,
    KeyLift.benchPress => l10n.anLiftBench,
    KeyLift.deadlift => l10n.anLiftDeadlift,
    KeyLift.overheadPress => l10n.anLiftOverhead,
  };

  String goal(TrainingGoal goal) => switch (goal) {
    TrainingGoal.buildMuscle => l10n.profileGoalBuildMuscle,
    TrainingGoal.getStronger => l10n.profileGoalGetStronger,
    TrainingGoal.generalFitness => l10n.profileGoalGeneralFitness,
    TrainingGoal.loseFat => l10n.profileGoalLoseFat,
  };

  String level(ExperienceLevel level) => switch (level) {
    ExperienceLevel.beginner => l10n.profileLevelBeginner,
    ExperienceLevel.intermediate => l10n.profileLevelIntermediate,
    ExperienceLevel.advanced => l10n.profileLevelAdvanced,
  };

  String get checkedFor => l10n.anCheckedFor(
    goal(check.settings.goal),
    l10n.inSentence(level(check.settings.level)),
  );

  /// "7 on target · 2 worth a look · 1 holding you back", leaving out
  /// counts of none.
  String counts(CheckSummary summary) => [
    if (summary.count(CheckStatus.onTarget) case final n when n > 0)
      l10n.anCountOnTarget(n),
    if (summary.count(CheckStatus.worthALook) case final n when n > 0)
      l10n.anCountWorthALook(n),
    if (summary.count(CheckStatus.holdingBack) case final n when n > 0)
      l10n.anCountHoldingBack(n),
  ].join(' · ');

  /// The program weeks a finding shows in; `null` outside a program or
  /// when it is about the program as a whole.
  String? weeksOf(Finding finding) {
    final weeks = finding.weeks;
    final total = check.weeks.length;
    if (check.program == null || total < 2 || weeks.isEmpty) return null;
    if (weeks.length == total) return l10n.anInEveryWeek;
    if (weeks.length == 1) return l10n.anInWeek('${weeks.single}');
    return l10n.anInWeeks(weekRanges(weeks));
  }
}

/// The colour that stands for [status], and its light tint.
(Color, Color) statusColors(BuildContext context, CheckStatus status) {
  final c = context.c;
  return switch (status) {
    CheckStatus.onTarget => (c.gr, c.grl),
    CheckStatus.worthALook => (c.am, c.aml),
    CheckStatus.holdingBack => (c.rd, c.rdl),
  };
}

IconData statusIcon(CheckStatus status) => switch (status) {
  CheckStatus.onTarget => Icons.check_circle_rounded,
  CheckStatus.worthALook => Icons.error_outline_rounded,
  CheckStatus.holdingBack => Icons.warning_amber_rounded,
};
