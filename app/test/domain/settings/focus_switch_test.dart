import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/settings/focus_switch.dart';
import 'package:soretoday/domain/settings/profile_sections.dart';

/// Switching the app focus in Profile (docs/APP_FOCUS.md 5.3): the
/// sheet's choice, when it asks or refuses, what it writes, and what
/// Profile shows in each focus (5.2).
void main() {
  const workouts = FocusChoice(AppFocus.workouts, wellness: false);
  const withWellness = FocusChoice(AppFocus.workouts, wellness: true);
  const wellness = FocusChoice(AppFocus.wellness, wellness: true);

  group('outcome', () {
    test('names the three outcomes', () {
      expect(
        focusOutcome(focus: AppFocus.workouts, wellnessEnabled: false),
        FocusOutcome.workouts,
      );
      expect(
        focusOutcome(focus: AppFocus.workouts, wellnessEnabled: true),
        FocusOutcome.workoutsAndWellness,
      );
      expect(
        focusOutcome(focus: AppFocus.wellness, wellnessEnabled: false),
        FocusOutcome.wellness,
      );
    });
  });

  group('the sheet', () {
    test('starts on the current focus with the Wellness switch as it is', () {
      expect(
        FocusChoice.current(focus: AppFocus.workouts, wellnessEnabled: false),
        workouts,
      );
      expect(
        FocusChoice.current(focus: AppFocus.workouts, wellnessEnabled: true),
        withWellness,
      );
    });

    test('from Wellness focus, Keep the Wellness tab starts on (P4)', () {
      final current = FocusChoice.current(
        focus: AppFocus.wellness,
        wellnessEnabled: false,
      );
      expect(current.copyWith(focus: AppFocus.workouts).wellness, isTrue);
    });

    test('nothing picked differently is no change', () {
      expect(workouts.differsFrom(workouts), isFalse);
      expect(wellness.differsFrom(wellness), isFalse);
      // The switch under Workouts means nothing while Wellness is picked.
      expect(
        const FocusChoice(
          AppFocus.wellness,
          wellness: false,
        ).differsFrom(wellness),
        isFalse,
      );
    });

    test('the Wellness switch alone is a change', () {
      expect(withWellness.differsFrom(workouts), isTrue);
      expect(workouts.differsFrom(withWellness), isTrue);
    });
  });

  group('the step Switch takes', () {
    FocusSwitchStep step(
      FocusChoice from,
      FocusChoice to, {
      bool busy = false,
    }) => focusSwitchStep(from: from, to: to, workoutInProgress: busy);

    test('unchanged does nothing', () {
      expect(step(workouts, workouts), FocusSwitchStep.unchanged);
      expect(step(wellness, wellness, busy: true), FocusSwitchStep.unchanged);
    });

    test('into Wellness asks first (P3)', () {
      expect(step(workouts, wellness), FocusSwitchStep.confirm);
      expect(step(withWellness, wellness), FocusSwitchStep.confirm);
    });

    test('into Wellness is refused while a workout runs (P5)', () {
      expect(step(workouts, wellness, busy: true), FocusSwitchStep.refused);
    });

    test('back to Workouts has no dialog, even mid-workout (P4)', () {
      expect(step(wellness, withWellness), FocusSwitchStep.apply);
      expect(step(wellness, workouts, busy: true), FocusSwitchStep.apply);
    });

    test('the Wellness switch under Workouts applies at once', () {
      expect(step(workouts, withWellness, busy: true), FocusSwitchStep.apply);
      expect(step(withWellness, workouts), FocusSwitchStep.apply);
    });
  });

  group('what a switch writes', () {
    test('into Wellness turns Wellness on too (1.1)', () {
      expect(
        focusSwitchWrites(
          const FocusChoice(AppFocus.wellness, wellness: false),
        ),
        {AppFocus.key: 'wellness', WellnessPrefs.keyEnabled: true},
      );
    });

    test('back to Workouts keeps the tab or turns it off', () {
      expect(focusSwitchWrites(withWellness), {
        AppFocus.key: 'workouts',
        WellnessPrefs.keyEnabled: true,
      });
      expect(focusSwitchWrites(workouts), {
        AppFocus.key: 'workouts',
        WellnessPrefs.keyEnabled: false,
      });
    });

    test('read back, the writes give the outcome chosen', () {
      for (final to in [workouts, withWellness, wellness]) {
        final prefs = AppPrefs.fromMap(focusSwitchWrites(to));
        expect(
          FocusChoice.current(
            focus: prefs.focus,
            wellnessEnabled: prefs.wellness.enabled,
          ).keepsWellness,
          to.keepsWellness,
        );
        expect(prefs.focus, to.focus);
      }
    });

    test('says when Wellness comes on, for its days to catch up', () {
      expect(focusSwitchTurnsWellnessOn(workouts, wellness), isTrue);
      expect(focusSwitchTurnsWellnessOn(workouts, withWellness), isTrue);
      expect(focusSwitchTurnsWellnessOn(withWellness, wellness), isFalse);
      expect(focusSwitchTurnsWellnessOn(wellness, workouts), isFalse);
    });
  });

  group('Profile sections (5.2)', () {
    test('Workouts focus: everything as before, no Body section', () {
      final sections = profileSections(AppFocus.workouts);
      expect(sections, isNot(contains(ProfileSection.body)));
      expect(sections.length, ProfileSection.values.length - 1);
      expect(sections.take(2), [
        ProfileSection.account,
        ProfileSection.appFocus,
      ]);
    });

    test('Wellness focus: only what matters without workouts', () {
      expect(profileSections(AppFocus.wellness), [
        ProfileSection.account,
        ProfileSection.appFocus,
        ProfileSection.wellness,
        ProfileSection.body,
        ProfileSection.data,
        ProfileSection.appearance,
        ProfileSection.units,
        ProfileSection.about,
      ]);
    });

    test('rows inside the sections that stay', () {
      expect(AppFocus.workouts.showsForeignImport, isTrue);
      expect(AppFocus.wellness.showsForeignImport, isFalse);
      expect(AppFocus.wellness.showsWorkoutUnits, isFalse);
      expect(AppFocus.wellness.showsWellnessSwitch, isFalse);
      expect(AppFocus.wellness.showsReadinessTraining, isFalse);
      expect(AppFocus.workouts.showsWellnessSwitch, isTrue);
      expect(AppFocus.workouts.showsReadinessTraining, isTrue);
    });
  });

  group('landing tab', () {
    test('stays where it is while that tab is shown', () {
      expect(
        landingTab(AppTab.profile, const [AppTab.today, AppTab.profile]),
        AppTab.profile,
      );
    });

    test('a tab that just disappeared lands on Today', () {
      final visible = visibleTabs(
        focus: AppFocus.wellness,
        wellnessEnabled: true,
      );
      expect(landingTab(AppTab.workouts, visible), AppTab.today);
      expect(landingTab(AppTab.progress, visible), AppTab.today);
    });
  });
}
