import '../../domain/generator/load_advice.dart';
import '../../domain/generator/session_target.dart';
import '../../domain/generator/smart_workout.dart';
import '../../domain/generator/workout_focus.dart';
import '../../domain/profile/exercise_preference.dart';
import '../../domain/profile/training_profile.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/formatting.dart';
import '../common/stats/muscle_labels.dart';
import '../common/unit_text.dart';
import 'generate_widgets.dart';

String goalLabel(AppLocalizations l10n, TrainingGoal goal) => switch (goal) {
  TrainingGoal.loseFat => l10n.profileGoalLoseFat,
  TrainingGoal.generalFitness => l10n.profileGoalGeneralFitness,
  TrainingGoal.buildMuscle => l10n.profileGoalBuildMuscle,
  TrainingGoal.getStronger => l10n.profileGoalGetStronger,
};

String levelLabel(AppLocalizations l10n, ExperienceLevel level) =>
    switch (level) {
      ExperienceLevel.beginner => l10n.profileLevelBeginner,
      ExperienceLevel.intermediate => l10n.profileLevelIntermediate,
      ExperienceLevel.advanced => l10n.profileLevelAdvanced,
    };

String splitLabel(AppLocalizations l10n, SplitPreference split) =>
    switch (split) {
      SplitPreference.auto => l10n.profileSplitAuto,
      SplitPreference.fullBody => l10n.profileSplitFullBody,
      SplitPreference.upperLower => l10n.profileSplitUpperLower,
      SplitPreference.pushPullLegs => l10n.profileSplitPushPullLegs,
    };

String varietyLabel(AppLocalizations l10n, ExerciseVariety variety) =>
    switch (variety) {
      ExerciseVariety.low => l10n.profileVarietyLow,
      ExerciseVariety.medium => l10n.profileVarietyMedium,
      ExerciseVariety.high => l10n.profileVarietyHigh,
    };

String preferenceLabel(AppLocalizations l10n, ExercisePreference preference) =>
    switch (preference) {
      ExercisePreference.favorite => l10n.profilePrefFavorite,
      ExercisePreference.less => l10n.profilePrefLess,
      ExercisePreference.never => l10n.profilePrefNever,
    };

String loadSourceLabel(AppLocalizations l10n, LoadSource source) =>
    switch (source) {
      LoadSource.progression => l10n.smartLoadProgression,
      LoadSource.estimatedMax => l10n.smartLoadMax,
      LoadSource.related => l10n.smartLoadRelated,
      LoadSource.starter => l10n.smartLoadStarter,
    };

/// A weight in the lifter's unit: `62.5 kg`.
String loadText(AppLocalizations l10n, double kilograms, WeightUnit unit) =>
    l10n.smartLoad(
      formatNumber(unit.fromKg(kilograms), l10n.localeName),
      unit.shownIn(l10n.localeName),
    );

/// What the session is called: the split day, or the muscles picked.
String sessionTitle(AppLocalizations l10n, SmartWorkout workout) {
  final focus = workout.target.focus;
  if (focus != null) return focusLabel(l10n, focus);
  return [
    for (final target in workout.target.targets.take(3))
      muscleLabel(l10n, target.muscle),
  ].join(', ');
}

/// Why the session trains what it does.
String sessionWhy(
  AppLocalizations l10n,
  SessionChoice choice,
  SmartWorkout workout,
) {
  final focus = workout.target.focus ?? WorkoutFocus.fullBody;
  return switch (choice) {
    AutoSession() => l10n.smartWhyAuto(focusLabel(l10n, focus)),
    SplitSession() => l10n.smartWhySplit(focusLabel(l10n, focus)),
    MuscleSession() => l10n.smartWhyMuscles,
  };
}
