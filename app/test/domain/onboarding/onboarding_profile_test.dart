import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/onboarding/onboarding_profile.dart';
import 'package:soretoday/domain/profile/training_profile.dart';

void main() {
  group('OnboardingProfile', () {
    test('nothing stored is nothing answered and not completed', () {
      final profile = OnboardingProfile.fromMap(const {});
      expect(profile.goal, isNull);
      expect(profile.experience, isNull);
      expect(profile.daysPerWeek, isNull);
      expect(profile.isCompleted, isFalse);
      expect(profile.historySource, isNull);
      expect(profile.isChecklistDismissed, isFalse);
    });

    test('answers survive a round trip through the store', () {
      const profile = OnboardingProfile(
        goal: TrainingGoal.buildMuscle,
        experience: ExperienceLevel.intermediate,
        daysPerWeek: 4,
        isCompleted: true,
        historySource: HistorySource.fresh,
        isChecklistDismissed: true,
      );
      final read = OnboardingProfile.fromMap(profile.toMap());
      expect(read.goal, TrainingGoal.buildMuscle);
      expect(read.experience, ExperienceLevel.intermediate);
      expect(read.daysPerWeek, 4);
      expect(read.isCompleted, isTrue);
      expect(read.historySource, HistorySource.fresh);
      expect(read.isChecklistDismissed, isTrue);
    });

    test('unknown or impossible values are left unanswered', () {
      final profile = OnboardingProfile.fromMap({
        TrainingProfile.settingsKey: {
          OnboardingProfile.keyGoal: 'fly',
          OnboardingProfile.keyDaysPerWeek: 9,
        },
        OnboardingProfile.keyCompleted: 'yes',
      });
      expect(profile.goal, isNull);
      expect(profile.daysPerWeek, isNull);
      expect(profile.isCompleted, isFalse);
    });

    test('a change keeps the other answers', () {
      const profile = OnboardingProfile(goal: TrainingGoal.getStronger);
      final changed = profile.withChanges({
        OnboardingProfile.keyDaysPerWeek: 3,
      });
      expect(changed.goal, TrainingGoal.getStronger);
      expect(changed.daysPerWeek, 3);
    });

    test('its own keys stay apart from the other settings', () {
      for (final key in const OnboardingProfile().toMap().keys) {
        if (key == TrainingProfile.settingsKey) continue;
        expect(key, startsWith('onboarding.'));
      }
    });

    test('goal, experience and days are read from the training profile', () {
      const training = TrainingProfile(
        goal: TrainingGoal.loseFat,
        level: ExperienceLevel.beginner,
        daysPerWeek: 2,
      );
      final profile = OnboardingProfile.fromMap({
        TrainingProfile.settingsKey: training.toJson(),
      });
      expect(profile.goal, TrainingGoal.loseFat);
      expect(profile.experience, ExperienceLevel.beginner);
      expect(profile.daysPerWeek, 2);
    });

    test('an answer changes only its field of a stored profile', () {
      const training = TrainingProfile(sessionMinutes: 45, prescribeRir: true);
      final stored = OnboardingProfile.withAnswers(training.toJson(), {
        OnboardingProfile.keyGoal: TrainingGoal.getStronger.name,
        OnboardingProfile.keyCompleted: true,
      });
      final read = TrainingProfile.fromJson(stored);
      expect(read.goal, TrainingGoal.getStronger);
      expect(read.sessionMinutes, 45);
      expect(read.prescribeRir, isTrue);
      expect(stored.containsKey(OnboardingProfile.keyCompleted), isFalse);
    });

    test('a profile of answers alone reads with defaults for the rest', () {
      final stored = OnboardingProfile.withAnswers(null, {
        OnboardingProfile.keyDaysPerWeek: 5,
      });
      expect(stored, {OnboardingProfile.keyDaysPerWeek: 5});
      final read = TrainingProfile.fromJson(stored);
      expect(read.daysPerWeek, 5);
      expect(read.goal, const TrainingProfile().goal);
    });
  });

  group('StartChoice', () {
    test('is kept by name and read back; unknown is unanswered', () {
      final profile = const OnboardingProfile().withChanges({
        OnboardingProfile.keyStart: StartChoice.smart.name,
      });
      expect(profile.startChoice, StartChoice.smart);
      expect(profile.toMap()[OnboardingProfile.keyStart], 'smart');
      expect(
        OnboardingProfile.fromMap({OnboardingProfile.keyStart: 'nonsense'})
            .startChoice,
        isNull,
      );
    });

    test('only a Smart start makes Today lead with the Smart workout', () {
      expect(firstRunLeadsWithSmart(StartChoice.smart), isTrue);
      for (final choice in [
        null,
        StartChoice.program,
        StartChoice.routine,
        StartChoice.workout,
      ]) {
        expect(firstRunLeadsWithSmart(choice), isFalse);
      }
    });
  });
}
