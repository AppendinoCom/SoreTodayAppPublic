import '../../../domain/profile/training_profile.dart';
import '../../../domain/settings/weight_unit.dart';
import '../../../domain/stats/muscle_progress.dart';
import '../../../domain/stats/progress_summary.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../body_weight/body_weight.dart';
import '../progress_text.dart';

/// How many of [muscles] could be judged, went up and went down.
({int assessed, int up, int down}) muscleCounts(List<MuscleProgress> muscles) {
  final judged = [
    for (final m in muscles)
      if (m.status != MuscleStatus.notEnoughData) m.status,
  ];
  return (
    assessed: judged.length,
    up: judged.where((s) => s == MuscleStatus.progressing).length,
    down: judged.where((s) => s == MuscleStatus.declining).length,
  );
}

/// The summary's headline: the answer to "am I progressing?".
String summaryHeadline(AppLocalizations l10n, ProgressVerdict verdict) =>
    switch (verdict) {
      ProgressVerdict.noData => l10n.pvFirstTitle,
      ProgressVerdict.notEnoughData => l10n.pvNotEnough,
      ProgressVerdict.nothingRecent => l10n.pvNothingRecent,
      ProgressVerdict.muscleGrowing => l10n.pvMuscleGrowing,
      ProgressVerdict.muscleHolding => l10n.pvMuscleHolding,
      ProgressVerdict.muscleSlipping => l10n.pvMuscleSlipping,
      ProgressVerdict.strengthUp => l10n.pvStrengthUp,
      ProgressVerdict.strengthHolding => l10n.pvStrengthHolding,
      ProgressVerdict.strengthDown => l10n.pvStrengthDown,
      ProgressVerdict.losingKeepingStrength => l10n.pvLosingKept,
      ProgressVerdict.losingStrengthSlipping => l10n.pvLosingSlipping,
      ProgressVerdict.losing => l10n.pvLosing,
      ProgressVerdict.weightHolding => l10n.pvWeightHolding,
      ProgressVerdict.weightGoingUp => l10n.pvWeightGoingUp,
      ProgressVerdict.trainingMore => l10n.pvTrainingMore,
      ProgressVerdict.trainingSteady => l10n.pvTrainingSteady,
      ProgressVerdict.trainingLess => l10n.pvTrainingLess,
    };

/// The line under the headline: the numbers behind it.
String summaryBody(
  AppLocalizations l10n,
  ProgressSummary summary, {
  required TrainingGoal? goal,
  required List<MuscleProgress> muscles,
  required WeightUnit unit,
}) {
  final counts = muscleCounts(muscles);
  final change = summary.change ?? 0;
  String rate() => weightChangeLabel(l10n, unit, change);
  return switch (summary.verdict) {
    ProgressVerdict.noData => l10n.pvFirstBody,
    ProgressVerdict.notEnoughData => switch (goal) {
      TrainingGoal.buildMuscle => l10n.pvNotEnoughMuscle,
      TrainingGoal.getStronger => l10n.pvNotEnoughStrength,
      TrainingGoal.loseFat => l10n.pvNotEnoughWeight,
      TrainingGoal.generalFitness || null => l10n.pvNotEnoughTraining,
    },
    ProgressVerdict.nothingRecent => l10n.pvNothingRecentBody,
    ProgressVerdict.muscleGrowing => l10n.pvMuscleGrowingBody(
      counts.up,
      counts.assessed,
    ),
    ProgressVerdict.muscleHolding => l10n.pvMuscleHoldingBody(
      counts.up,
      counts.assessed,
    ),
    ProgressVerdict.muscleSlipping => l10n.pvMuscleSlippingBody(
      counts.down,
      counts.assessed,
    ),
    ProgressVerdict.strengthUp => l10n.pvStrengthUpBody(
      formatChange(l10n, change),
    ),
    ProgressVerdict.strengthHolding => l10n.pvStrengthHoldingBody(
      formatChange(l10n, change),
    ),
    ProgressVerdict.strengthDown => l10n.pvStrengthDownBody(
      formatChange(l10n, change),
    ),
    ProgressVerdict.losingKeepingStrength => l10n.pvLosingKeptBody(rate()),
    ProgressVerdict.losingStrengthSlipping => l10n.pvLosingSlippingBody(rate()),
    ProgressVerdict.losing => l10n.pvLosingBody(rate()),
    ProgressVerdict.weightHolding ||
    ProgressVerdict.weightGoingUp => l10n.pvWeightRateBody(rate()),
    ProgressVerdict.trainingMore ||
    ProgressVerdict.trainingSteady ||
    ProgressVerdict.trainingLess => l10n.pvTrainingBody,
  };
}

/// Whether the verdict is news the lifter may want to act on.
bool isCaution(ProgressVerdict verdict) => const {
  ProgressVerdict.muscleSlipping,
  ProgressVerdict.strengthDown,
  ProgressVerdict.losingStrengthSlipping,
  ProgressVerdict.trainingLess,
  ProgressVerdict.nothingRecent,
}.contains(verdict);
