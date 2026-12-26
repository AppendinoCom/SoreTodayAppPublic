import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/prefs_provider.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/wellness/check_in_reminders.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/data/workout_reminders.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/features/wellness/wellness.dart';

import '../../support/test_database.dart';
import '../week_plan/week_harness.dart';

/// The check-in reminder is set, moved and taken back with the settings
/// and the day's check-in (docs/APP_FOCUS.md decision 1).
void main() {
  // Monday 14 December 2026, 7:00.
  final now = DateTime(2026, 12, 14, 7);
  late AppDatabase db;
  late FakeReminders checkIns;
  late FakeReminders workouts;
  late ProviderContainer container;

  setUp(() {
    db = testDatabase();
    checkIns = FakeReminders();
    workouts = FakeReminders();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        checkInRemindersProvider.overrideWithValue(checkIns),
        workoutRemindersProvider.overrideWithValue(workouts),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> settle() async {
    for (var i = 0; i < 8; i++) {
      await pumpEventQueue();
    }
  }

  Future<void> set(Map<String, Object?> values) async {
    await container.read(prefsProvider.notifier).setAll(values);
    await settle();
  }

  const on = {
    WellnessPrefs.keyEnabled: true,
    WellnessPrefs.keyDailyCheckIn: true,
    WellnessPrefs.keyCheckInReminder: true,
  };

  test('sets the days ahead, drops today once checked in', () async {
    keepCheckInReminderCurrent(container);
    await settle();
    expect(checkIns.scheduled, isNull);

    await set(on);
    expect(checkIns.scheduled, hasLength(7));
    expect(checkIns.scheduled!.first, DateTime(2026, 12, 14, 8));
    expect(checkIns.title, 'Morning check-in');

    await CheckInRepository(db).save(
      CheckIn(
        day: CalendarDay.of(now),
        soreness: 2,
        rested: 4,
        stress: 2,
        answeredAt: now,
      ),
    );
    await settle();
    expect(checkIns.scheduled!.first, DateTime(2026, 12, 15, 8));
    // The workout reminder is another set of notifications.
    expect((workouts.scheduled, workouts.cancels), (null, 0));
  });

  test('turning the daily check-in off takes them back', () async {
    await _putAll(db, on);
    keepCheckInReminderCurrent(container);
    await settle();
    expect(checkIns.scheduled, isNotNull);

    await set({WellnessPrefs.keyDailyCheckIn: false});
    expect(checkIns.scheduled, isNull);
    expect(checkIns.cancels, greaterThan(0));
  });

  test('Workouts focus without Wellness sets none', () async {
    await _putAll(db, {...on, WellnessPrefs.keyEnabled: false});
    keepCheckInReminderCurrent(container);
    await settle();
    expect(checkIns.scheduled, isNull);

    // Wellness focus turns it on without the Wellness switch.
    await set({AppFocus.key: AppFocus.wellness.name});
    expect(checkIns.scheduled, hasLength(7));
  });
}

Future<void> _putAll(AppDatabase db, Map<String, Object?> values) async {
  for (final MapEntry(:key, :value) in values.entries) {
    await SettingsRepository(db).put(key, value);
  }
}
