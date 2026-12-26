import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/onboarding/onboarding_flow.dart';
import 'package:soretoday/domain/onboarding/onboarding_profile.dart';
import 'package:soretoday/domain/onboarding/onboarding_wellness.dart';
import 'package:soretoday/domain/settings/app_focus.dart';
import 'package:soretoday/domain/settings/focus_switch.dart';

import '../../support/shared_sheets.dart';

typedef _Json = Map<String, Object?>;

/// The first start as the web keeps it too (`fixtures/first-start.json`):
/// what is answered on one is not asked again on the other.
void main() {
  final shared = sharedFixture('first-start');

  FocusOutcome outcomeOf(_Json of) =>
      FocusOutcome.values.byName(of['outcome']! as String);

  test('is kept in these settings', () {
    expect(shared['keys'], {
      'completed': OnboardingProfile.keyCompleted,
      'step': OnboardingProfile.keyStep,
      'history': OnboardingProfile.keyHistory,
      'start': OnboardingProfile.keyStart,
      'listHidden': OnboardingProfile.keyChecklistDismissed,
    });
    expect(shared['answers'], {
      'goal': [for (final goal in TrainingGoal.values) goal.name],
      'level': [for (final level in ExperienceLevel.values) level.name],
      'start': [for (final choice in StartChoice.values) choice.name],
    });
  });

  for (final path in casesOf(shared, 'steps')) {
    test('steps of ${path['outcome']}', () {
      final steps = onboardingSteps(outcomeOf(path));
      expect([for (final step in steps) step.name], path['app']);
    });
  }

  for (final left in casesOf(shared, 'resume')) {
    test('left at ${left['left']} on the path of ${left['outcome']}', () {
      final flow = OnboardingFlow.resume(
        left['left'] as String?,
        outcome: outcomeOf(left),
      );
      expect(flow.step.name, left['app']);
    });
  }

  for (final each in casesOf(shared, 'focus')) {
    final choice = each['choice']! as _Json;
    test('the focus $choice', () {
      final picked = FocusChoice(
        AppFocus.values.byName(choice['focus']! as String),
        wellness: choice['wellness']! as bool,
      );
      expect(focusAnswerWrites(picked), each['writes']);
    });
  }

  for (final each in casesOf(shared, 'reads')) {
    test('reads what was ${each['name']}', () {
      final read = OnboardingProfile.fromMap(each['settings']! as _Json);
      expect({
        'goal': read.goal?.name,
        'level': read.experience?.name,
        'daysPerWeek': read.daysPerWeek,
        'completed': read.isCompleted,
        'step': read.resumeStep,
        'history': read.historySource?.name,
        'start': read.startChoice?.name,
        'listHidden': read.isChecklistDismissed,
      }, each['profile']);
    });
  }
}
