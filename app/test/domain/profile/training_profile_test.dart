import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/generator/goal_prescription.dart';
import 'package:soretoday/domain/profile/exercise_preference.dart';
import 'package:soretoday/domain/profile/training_profile.dart';

void main() {
  group('training profile', () {
    test('goes to JSON and back', () {
      const profile = TrainingProfile(
        goal: TrainingGoal.getStronger,
        level: ExperienceLevel.advanced,
        daysPerWeek: 5,
        sessionMinutes: 75,
        split: SplitPreference.upperLower,
        prescribeRir: true,
        variety: ExerciseVariety.high,
      );
      expect(TrainingProfile.fromJson(profile.toJson()), profile);
    });

    test('missing or odd values keep their defaults', () {
      expect(TrainingProfile.fromJson(null), const TrainingProfile());
      expect(
        TrainingProfile.fromJson({
          'goal': 'fly',
          'daysPerWeek': 12,
          'sessionMinutes': 'long',
        }),
        const TrainingProfile(),
      );
    });

    test('auto split follows the days per week', () {
      SplitPreference split(int days) =>
          TrainingProfile(daysPerWeek: days).resolvedSplit;
      expect(split(2), SplitPreference.fullBody);
      expect(split(3), SplitPreference.fullBody);
      expect(split(4), SplitPreference.upperLower);
      expect(split(6), SplitPreference.pushPullLegs);
      expect(
        const TrainingProfile(
          daysPerWeek: 6,
          split: SplitPreference.fullBody,
        ).resolvedSplit,
        SplitPreference.fullBody,
      );
    });
  });

  group('exercise preferences', () {
    test('are read from their own settings, one per exercise', () {
      final preferences = ExercisePreferences.fromSettings({
        'weightUnit': 'kg',
        ExercisePreferences.settingsKeyOf('a'): 'favorite',
        ExercisePreferences.settingsKeyOf('b'): 'never',
        ExercisePreferences.settingsKeyOf('c'): 'nonsense',
      });
      expect(preferences.of('a'), ExercisePreference.favorite);
      expect(preferences.isExcluded('b'), isTrue);
      expect(preferences.of('c'), isNull);
      expect(preferences.marked(ExercisePreference.never), {'b'});
    });

    test('can be set and cleared', () {
      final marked = const ExercisePreferences().withPreference(
        'x',
        ExercisePreference.less,
      );
      expect(marked.of('x'), ExercisePreference.less);
      expect(marked.withPreference('x', null).isEmpty, isTrue);
    });
  });

  group('prescription', () {
    test('strength is heavier than muscle, muscle than fat loss', () {
      final strong = prescriptionFor(
        TrainingGoal.getStronger,
        ExperienceLevel.intermediate,
      );
      final muscle = prescriptionFor(
        TrainingGoal.buildMuscle,
        ExperienceLevel.intermediate,
      );
      final fat = prescriptionFor(
        TrainingGoal.loseFat,
        ExperienceLevel.intermediate,
      );
      expect(strong.compoundReps.max, lessThan(muscle.compoundReps.max!));
      expect(muscle.compoundReps.max, lessThan(fat.compoundReps.max!));
      expect(strong.compoundRest, greaterThan(muscle.compoundRest));
      expect(muscle.compoundRest, greaterThan(fat.compoundRest));
    });

    test('a beginner does less weekly work than an advanced lifter', () {
      final beginner = prescriptionFor(
        TrainingGoal.buildMuscle,
        ExperienceLevel.beginner,
      );
      final advanced = prescriptionFor(
        TrainingGoal.buildMuscle,
        ExperienceLevel.advanced,
      );
      expect(beginner.weeklySets, lessThan(advanced.weeklySets));
      expect(beginner.maxSets, lessThan(advanced.maxSets));
      expect(beginner.compoundRir, greaterThan(advanced.compoundRir));
    });
  });
}
