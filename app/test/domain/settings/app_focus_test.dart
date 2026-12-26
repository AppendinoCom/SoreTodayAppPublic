import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';
import 'package:soretoday/domain/sync/sync_scope.dart';

/// The app focus (docs/APP_FOCUS.md part 1): the stored preference, the
/// one rule for "is Wellness on", the tabs and the reminders.
void main() {
  group('stored focus', () {
    test('no key is Workouts, so nothing changes for anyone', () {
      final prefs = AppPrefs.fromMap(const {});
      expect(prefs.focus, AppFocus.workouts);
      expect(prefs.wellnessActive, isFalse);
      expect(AppFocus.fromStored(null), AppFocus.workouts);
    });

    test('an unknown value is Workouts', () {
      expect(AppFocus.fromStored('cardio'), AppFocus.workouts);
      expect(AppFocus.fromStored(3), AppFocus.workouts);
    });

    test('is stored under its own key and read back', () {
      final prefs = AppPrefs.fromMap(const {AppFocus.key: 'wellness'});
      expect(prefs.focus, AppFocus.wellness);
      expect(prefs.toMap()[AppFocus.key], 'wellness');
      expect(AppPrefs.fromMap(prefs.toMap()).focus, AppFocus.wellness);
      expect(
        AppPrefs.fromMap(const {})
            .withChanges({AppFocus.key: 'wellness'})
            .focus,
        AppFocus.wellness,
      );
    });

    test('syncs with the other preferences (Decision 4)', () {
      expect(deviceOnlySettings, isNot(contains(AppFocus.key)));
      expect(
        isSyncedRow(SyncCollection.settings, AppFocus.key, const {'v': 1}),
        isTrue,
      );
    });
  });

  group('wellnessActive', () {
    test('Wellness focus is always on; Workouts focus follows the switch', () {
      for (final (focus, enabled, active) in [
        (AppFocus.workouts, false, false),
        (AppFocus.workouts, true, true),
        (AppFocus.wellness, false, true),
        (AppFocus.wellness, true, true),
      ]) {
        expect(
          isWellnessActive(focus: focus, wellnessEnabled: enabled),
          active,
        );
        final prefs = AppPrefs.fromMap({
          AppFocus.key: focus.name,
          WellnessPrefs.keyEnabled: enabled,
        });
        expect(prefs.wellnessActive, active);
        expect(prefs.wellness.active, active);
        // The stored switch stays what was stored.
        expect(prefs.wellness.enabled, enabled);
      }
    });
  });

  group('visibleTabs', () {
    test('Workouts: four tabs', () {
      expect(visibleTabs(focus: AppFocus.workouts, wellnessEnabled: false), [
        AppTab.today,
        AppTab.workouts,
        AppTab.progress,
        AppTab.profile,
      ]);
    });

    test('Workouts + Wellness: five tabs', () {
      expect(visibleTabs(focus: AppFocus.workouts, wellnessEnabled: true), [
        AppTab.today,
        AppTab.workouts,
        AppTab.progress,
        AppTab.wellness,
        AppTab.profile,
      ]);
    });

    test('Wellness: three tabs, whatever the stored switch says', () {
      for (final enabled in [false, true]) {
        expect(
          visibleTabs(focus: AppFocus.wellness, wellnessEnabled: enabled),
          [AppTab.today, AppTab.wellness, AppTab.profile],
        );
      }
    });
  });

  group('workout reminders', () {
    test('scheduled only when on and in Workouts focus', () {
      for (final (focus, on, scheduled) in [
        (AppFocus.workouts, true, true),
        (AppFocus.workouts, false, false),
        (AppFocus.wellness, true, false),
        (AppFocus.wellness, false, false),
      ]) {
        expect(
          workoutRemindersScheduled(focus: focus, reminderOn: on),
          scheduled,
        );
      }
    });

    test('their settings are kept in Wellness focus', () {
      final prefs = AppPrefs.fromMap(const {
        AppFocus.key: 'wellness',
        AppPrefs.keyWorkoutReminder: true,
        AppPrefs.keyReminderMinutes: 420,
      });
      expect(prefs.workoutReminder, isTrue);
      expect(prefs.reminderMinutes, 420);
    });
  });
}
