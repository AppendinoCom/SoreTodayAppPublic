import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/model/exercise.dart';
import '../../domain/profile/training_profile.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/stats/muscle_progress.dart';
import '../../domain/stats/strength_trend.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/formatting.dart';
import '../common/sentence_case.dart';
import '../common/stats/stats_format.dart';
import '../history/insights/volume_widgets.dart';
import 'progress_providers.dart';

String goalName(AppLocalizations l10n, TrainingGoal goal) => switch (goal) {
  TrainingGoal.loseFat => l10n.profileGoalLoseFat,
  TrainingGoal.generalFitness => l10n.profileGoalGeneralFitness,
  TrainingGoal.buildMuscle => l10n.profileGoalBuildMuscle,
  TrainingGoal.getStronger => l10n.profileGoalGetStronger,
};

/// What the screen puts first for [goal].
String goalHint(AppLocalizations l10n, TrainingGoal goal) => switch (goal) {
  TrainingGoal.buildMuscle => l10n.pgGoalHintBuildMuscle,
  TrainingGoal.getStronger => l10n.pgGoalHintGetStronger,
  TrainingGoal.loseFat => l10n.pgGoalHintLoseFat,
  TrainingGoal.generalFitness => l10n.pgGoalHintGeneralFitness,
};

String statusLabel(AppLocalizations l10n, MuscleStatus status) =>
    switch (status) {
      MuscleStatus.progressing => l10n.pgStatusProgressing,
      MuscleStatus.holding => l10n.pgStatusHolding,
      MuscleStatus.stagnating => l10n.pgStatusStagnating,
      MuscleStatus.declining => l10n.pgStatusDeclining,
      MuscleStatus.notEnoughData => l10n.pgStatusNoData,
    };

Color statusColor(AppPalette c, MuscleStatus status) => switch (status) {
  MuscleStatus.progressing => c.gr,
  MuscleStatus.holding => c.bl,
  MuscleStatus.stagnating => c.am,
  MuscleStatus.declining => c.rd,
  MuscleStatus.notEnoughData => c.mu,
};

/// A relative change as `+4 %` or `−3 %`, whole percent.
String formatChange(AppLocalizations l10n, double change) {
  final percent = (change * 100).round();
  return l10n.pgChange(
    percent > 0 ? '+' : (percent < 0 ? '−' : '±'),
    formatNumber(percent.abs(), l10n.localeName),
  );
}

/// A best set as the lifter reads it: `82.5 kg × 8`, with its reps in
/// reserve when they were counted.
String formatBestSet(AppLocalizations l10n, BestSet set, WeightUnit unit) {
  final plain =
      '${formatWeight(set.weight, unit, l10n.localeName)} × ${set.reps}';
  final rir = set.rir;
  return rir == null
      ? plain
      : l10n.pgSetRir(plain, formatNumber(rir, l10n.localeName));
}

/// One lift's move in plain words: `Bench Press: 80 kg × 8 → 85 kg × 8`.
String liftLine(
  AppLocalizations l10n,
  ExerciseTrend lift,
  Map<String, Exercise> exercises,
  WeightUnit unit,
) => l10n.pgReasonLift(
  exercises[lift.exerciseId]?.name ?? lift.exerciseId,
  formatBestSet(l10n, lift.earlier, unit),
  formatBestSet(l10n, lift.recent, unit),
);

/// Why [progress] has its status, in one line.
String muscleReason(
  AppLocalizations l10n,
  MuscleProgress progress,
  Map<String, Exercise> exercises,
  WeightUnit unit,
) {
  final locale = l10n.localeName;
  switch (progress.status) {
    case MuscleStatus.progressing:
      return liftLine(l10n, progress.best!, exercises, unit);
    case MuscleStatus.declining:
      return liftLine(l10n, progress.worst!, exercises, unit);
    case MuscleStatus.stagnating:
      return l10n.pgReasonStagnating(
        formatSets(progress.recentSetsPerWeek, locale),
      );
    case MuscleStatus.holding:
      final ups = progress.lifts
          .where((l) => l.direction == StrengthDirection.up)
          .length;
      final downs = progress.lifts
          .where((l) => l.direction == StrengthDirection.down)
          .length;
      if (ups > 0 && downs > 0) {
        return l10n.pgReasonMixed(
          _names(progress.lifts, StrengthDirection.up, exercises),
          _names(progress.lifts, StrengthDirection.down, exercises),
        );
      }
      return l10n.pgReasonLessWork(
        formatSets(progress.earlierSetsPerWeek, locale),
        formatSets(progress.recentSetsPerWeek, locale),
      );
    case MuscleStatus.notEnoughData:
      return switch (progress.noTrendReason) {
        NoTrendReason.notTrainedRecently => l10n.pgReasonNotRecently,
        NoTrendReason.noLoads => l10n.pgReasonNoLoads,
        _ => l10n.pgReasonTooFew,
      };
  }
}

String _names(
  List<ExerciseTrend> lifts,
  StrengthDirection direction,
  Map<String, Exercise> exercises,
) => [
  for (final lift in lifts)
    if (lift.direction == direction)
      exercises[lift.exerciseId]?.name ?? lift.exerciseId,
].join(', ');

String rangeLabel(AppLocalizations l10n, ProgressRange range) =>
    switch (range) {
      ProgressRange.fourWeeks => l10n.pvRange4w,
      ProgressRange.threeMonths => l10n.pvRange3m,
      ProgressRange.oneYear => l10n.pvRange1y,
    };

/// What a card read over the picked [range] compares.
String windowCaption(AppLocalizations l10n, ProgressRange range) =>
    range == ProgressRange.fourWeeks
    ? l10n.pgWindow
    : l10n.pvRangeWindow(l10n.inSentence(rangeLabel(l10n, range)));
