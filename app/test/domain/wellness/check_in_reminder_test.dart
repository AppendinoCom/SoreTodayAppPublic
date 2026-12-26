import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';
import 'package:soretoday/domain/sync/sync_scope.dart';
import 'package:soretoday/domain/wellness/check_in_reminder.dart';

/// The check-in reminder (docs/APP_FOCUS.md decision 1): whether it is
/// scheduled, and when.
void main() {
  // Monday 14 December 2026, 7:00.
  final now = DateTime(2026, 12, 14, 7);
  const on = WellnessPrefs(
    enabled: true,
    dailyCheckIn: true,
    checkInReminder: true,
  );

  List<DateTime>? times(
    WellnessPrefs prefs, {
    DateTime? at,
    bool answered = false,
    int days = 3,
  }) => checkInReminderTimes(
    prefs,
    now: at ?? now,
    answeredToday: answered,
    days: days,
  );

  test('off by default, at 8:00 once turned on', () {
    const prefs = WellnessPrefs();
    expect(prefs.checkInReminder, isFalse);
    expect(prefs.checkInReminderMinutes, 8 * 60);
    expect(times(prefs), isNull);
  });

  test('each day at the chosen time, today while still ahead', () {
    expect(times(on), [
      DateTime(2026, 12, 14, 8),
      DateTime(2026, 12, 15, 8),
      DateTime(2026, 12, 16, 8),
    ]);
    expect(times(on, at: DateTime(2026, 12, 14, 9)), [
      DateTime(2026, 12, 15, 8),
      DateTime(2026, 12, 16, 8),
    ]);
  });

  test('not today once its check-in is done or put away', () {
    expect(times(on, answered: true), [
      DateTime(2026, 12, 15, 8),
      DateTime(2026, 12, 16, 8),
    ]);
    const skipped = WellnessPrefs(
      enabled: true,
      dailyCheckIn: true,
      checkInReminder: true,
      checkInSkipped: {'2026-12-14'},
    );
    expect(times(skipped)?.first, DateTime(2026, 12, 15, 8));
  });

  test('follows the stored time', () {
    final prefs = WellnessPrefs.fromMap({
      ...on.toMap(),
      WellnessPrefs.keyCheckInReminderMinutes: 6 * 60 + 30,
    });
    expect(times(prefs, days: 2), [DateTime(2026, 12, 15, 6, 30)]);
    final odd = WellnessPrefs.fromMap({
      WellnessPrefs.keyCheckInReminderMinutes: 24 * 60,
    });
    expect(odd.checkInReminderMinutes, 8 * 60);
  });

  test('never in Workouts focus without Wellness', () {
    const prefs = WellnessPrefs(dailyCheckIn: true, checkInReminder: true);
    expect(prefs.active, isFalse);
    expect(times(prefs), isNull);
  });

  test('in Wellness focus, whatever the Wellness switch says', () {
    const prefs = WellnessPrefs(
      focus: AppFocus.wellness,
      dailyCheckIn: true,
      checkInReminder: true,
    );
    expect(times(prefs), hasLength(3));
  });

  test('turning the daily check-in off stops it', () {
    const prefs = WellnessPrefs(enabled: true, checkInReminder: true);
    expect(times(prefs), isNull);
  });

  test('the switch and its time stay on this phone, like the workout '
      'reminder', () {
    for (final key in [
      WellnessPrefs.keyCheckInReminder,
      WellnessPrefs.keyCheckInReminderMinutes,
      AppPrefs.keyWorkoutReminder,
    ]) {
      expect(isSyncedRow(SyncCollection.settings, key, {}), isFalse);
    }
  });
}
