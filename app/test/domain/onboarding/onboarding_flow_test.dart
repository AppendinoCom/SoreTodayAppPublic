import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/onboarding/onboarding_flow.dart';
import 'package:soretoday/domain/onboarding/onboarding_wellness.dart';
import 'package:soretoday/domain/settings/app_focus.dart';
import 'package:soretoday/domain/settings/focus_switch.dart';
import 'package:soretoday/domain/settings/wellness_prefs.dart';

const _l = OnboardingStep.language;
const _w = OnboardingStep.welcome;
const _f = OnboardingStep.focus;
const _training = [
  OnboardingStep.goal,
  OnboardingStep.experience,
  OnboardingStep.days,
  OnboardingStep.place,
];

/// Walks [flow] forward to its end, every step on the way.
List<OnboardingStep> _walk(OnboardingFlow flow) {
  final seen = [flow.step];
  while (!flow.isLast) {
    flow = flow.next();
    seen.add(flow.step);
  }
  return seen;
}

void main() {
  group('the steps of each outcome (APP_FOCUS.md 2.3)', () {
    test('Workouts: 10 screens, the guide swapped for the focus question', () {
      final steps = onboardingSteps(FocusOutcome.workouts);
      expect(steps, [
        _l,
        _w,
        _f,
        ..._training,
        OnboardingStep.history,
        OnboardingStep.server,
        OnboardingStep.start,
      ]);
      expect(steps, hasLength(10));
    });

    test('Workouts + Wellness: 12 screens, connect and check-in after '
        'the training questions', () {
      final steps = onboardingSteps(FocusOutcome.workoutsAndWellness);
      expect(steps, [
        _l,
        _w,
        _f,
        ..._training,
        OnboardingStep.connect,
        OnboardingStep.checkIn,
        OnboardingStep.history,
        OnboardingStep.server,
        OnboardingStep.start,
      ]);
    });

    test('Wellness: 8 screens, no training questions, history or start', () {
      expect(onboardingSteps(FocusOutcome.wellness), [
        _l,
        _w,
        _f,
        OnboardingStep.connect,
        OnboardingStep.checkIn,
        OnboardingStep.sleepGoal,
        OnboardingStep.server,
        OnboardingStep.ready,
      ]);
    });

    test('without a health store the connect step is left out', () {
      for (final outcome in FocusOutcome.values) {
        expect(
          onboardingSteps(outcome, canConnect: false),
          isNot(contains(OnboardingStep.connect)),
        );
      }
      expect(onboardingSteps(FocusOutcome.wellness, canConnect: false), [
        _l,
        _w,
        _f,
        OnboardingStep.checkIn,
        OnboardingStep.sleepGoal,
        OnboardingStep.server,
        OnboardingStep.ready,
      ]);
    });

    test('where the data lives is the last question of every path', () {
      for (final outcome in FocusOutcome.values) {
        final steps = onboardingSteps(outcome);
        expect(steps[steps.length - 2], OnboardingStep.server);
      }
    });

    test('the old guide step is gone from every path', () {
      expect(
        OnboardingStep.values.map((s) => s.name),
        isNot(contains('wellness')),
      );
    });
  });

  group('next, back and progress', () {
    test('walk each path to its end, and no further', () {
      for (final outcome in FocusOutcome.values) {
        final flow = OnboardingFlow(_l, outcome: outcome);
        expect(flow.back().step, _l);
        final seen = _walk(flow);
        expect(seen, onboardingSteps(outcome));
        final last = OnboardingFlow(seen.last, outcome: outcome);
        expect(last.isLast, isTrue);
        expect(last.next().step, seen.last);
        expect(last.back().step, seen[seen.length - 2]);
      }
    });

    test('the progress bar counts the steps of the chosen path', () {
      const workouts = OnboardingFlow(_f);
      expect(workouts.position, 1);
      expect(workouts.questionCount, 8);
      const both = OnboardingFlow(
        _f,
        outcome: FocusOutcome.workoutsAndWellness,
      );
      expect(both.questionCount, 10);
      const wellness = OnboardingFlow(
        OnboardingStep.ready,
        outcome: FocusOutcome.wellness,
      );
      expect(wellness.position, 6);
      expect(wellness.questionCount, 6);
      expect(const OnboardingFlow(OnboardingStep.start).position, 8);
    });

    test('the language and the welcome have no progress bar', () {
      const language = OnboardingFlow(_l);
      expect(language.isFirst, isTrue);
      expect(language.isOpening, isTrue);
      expect(language.next().step, _w);
      expect(language.next().isOpening, isTrue);
      expect(language.next().next().isOpening, isFalse);
      expect(OnboardingFlow.resume('welcome').step, _w);
    });

    test('a pick on the focus question changes the steps after it', () {
      const flow = OnboardingFlow(_f);
      final wellness = flow.withOutcome(FocusOutcome.wellness);
      expect(wellness.step, _f);
      expect(wellness.questionCount, 6);
      expect(wellness.next().step, OnboardingStep.connect);
      expect(flow.next().step, OnboardingStep.goal);
      expect(wellness.back().step, _w);
    });
  });

  group('resuming a first start left half-way (1.2)', () {
    test('opens at the stored step of the path', () {
      expect(OnboardingFlow.resume(null).step, _l);
      expect(OnboardingFlow.resume('place').step, OnboardingStep.place);
      expect(
        OnboardingFlow.resume('sleepGoal', outcome: FocusOutcome.wellness).step,
        OnboardingStep.sleepGoal,
      );
    });

    test('a stored step this path does not have starts over', () {
      // A step of an older version (the Wellness guide).
      expect(OnboardingFlow.resume('wellness').step, _l);
      expect(OnboardingFlow.resume('nonsense').step, _l);
      // A training question in Wellness focus, the sleep goal in Workouts.
      expect(
        OnboardingFlow.resume('goal', outcome: FocusOutcome.wellness).step,
        _l,
      );
      expect(OnboardingFlow.resume('sleepGoal').step, _l);
      // Connect on a phone without a health store.
      expect(
        OnboardingFlow.resume(
          'connect',
          outcome: FocusOutcome.wellness,
          canConnect: false,
        ).step,
        _l,
      );
    });

    test('an install from before the focus resumes in Workouts', () {
      // No appFocus stored: the outcome the prefs give is Workouts.
      final outcome = focusOutcome(
        focus: AppFocus.fromStored(null),
        wellnessEnabled: false,
      );
      final flow = OnboardingFlow.resume('days', outcome: outcome);
      expect(flow.step, OnboardingStep.days);
      expect(flow.next().step, OnboardingStep.place);
      expect(flow.next().next().step, OnboardingStep.history);
    });
  });

  group('what the wellness steps decide', () {
    test('answering the focus question writes the focus, the switch and '
        'marks the guide seen', () {
      expect(
        focusAnswerWrites(
          const FocusChoice(AppFocus.wellness, wellness: false),
        ),
        {
          AppFocus.key: 'wellness',
          WellnessPrefs.keyEnabled: true,
          WellnessPrefs.keyGuideSeen: true,
        },
      );
      expect(
        focusAnswerWrites(const FocusChoice(AppFocus.workouts, wellness: true)),
        {
          AppFocus.key: 'workouts',
          WellnessPrefs.keyEnabled: true,
          WellnessPrefs.keyGuideSeen: true,
        },
      );
      expect(
        focusAnswerWrites(
          const FocusChoice(AppFocus.workouts, wellness: false),
        ),
        {
          AppFocus.key: 'workouts',
          WellnessPrefs.keyEnabled: false,
          WellnessPrefs.keyGuideSeen: true,
        },
      );
    });

    test('the check-in is on by default only in Wellness focus without a '
        'health source', () {
      expect(
        checkInOnByDefault(outcome: FocusOutcome.wellness, connected: false),
        isTrue,
      );
      expect(
        checkInOnByDefault(outcome: FocusOutcome.wellness, connected: true),
        isFalse,
      );
      expect(
        checkInOnByDefault(
          outcome: FocusOutcome.workoutsAndWellness,
          connected: false,
        ),
        isFalse,
      );
    });

    test('the sleep goal steps by 15 minutes within 6 to 10 hours', () {
      expect(steppedSleepGoal(480, up: true), 495);
      expect(steppedSleepGoal(480, up: false), 465);
      expect(steppedSleepGoal(600, up: true), 600);
      expect(steppedSleepGoal(360, up: false), 360);
    });

    test('the health read on the closing page', () {
      expect(
        healthReadState(connected: false, backfilled: true),
        HealthReadState.notConnected,
      );
      expect(
        healthReadState(connected: true, backfilled: false),
        HealthReadState.reading,
      );
      expect(
        healthReadState(connected: true, backfilled: true),
        HealthReadState.read,
      );
    });

    test('only Workouts focus asks to write when connecting', () {
      expect(healthWritesAskedOnConnect(AppFocus.workouts), isTrue);
      expect(healthWritesAskedOnConnect(AppFocus.wellness), isFalse);
    });
  });
}
