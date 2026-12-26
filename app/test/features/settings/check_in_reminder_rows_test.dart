import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/wellness/check_in_reminders.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';

import '../../support/fake_health_store.dart';
import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/under_bars.dart';
import '../body_weight/body_harness.dart';
import '../week_plan/week_harness.dart';

const _checkIn = Key('settings_wellness_check_in');
const _reminder = Key('settings_check_in_reminder');
const _time = Key('settings_check_in_reminder_time');

/// Profile → Wellness, scrolled to the daily check-in.
Future<void> _open(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(FloatingTabBar),
      matching: find.text('Profile'),
    ),
  );
  await tester.pumpAndSettle();
  await scrollClear(
    tester,
    find.byKey(const Key('settings_wellness')),
    300,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.tap(find.byKey(const Key('settings_wellness')));
  await tester.pumpAndSettle();
  await scrollClear(
    tester,
    find.byKey(_checkIn),
    300,
    scrollable: find.descendant(
      of: find.byKey(const Key('wellness_settings')),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.pumpAndSettle();
}

Future<WellnessPrefs> _stored(WidgetTester tester, AppDatabase db) async =>
    AppPrefs.fromMap(
      (await tester.runAsync(() => SettingsRepository(db).all()))!,
    ).wellness;

/// The check-in reminder's rows sit under the daily check-in in Profile →
/// Wellness while Wellness is active (docs/APP_FOCUS.md 5.2, decision 1).
void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  Future<FakeReminders> pump(
    WidgetTester tester,
    Map<String, Object?> settings, {
    bool allow = true,
  }) async {
    for (final MapEntry(:key, :value) in settings.entries) {
      await SettingsRepository(db).put(key, value);
    }
    final reminders = FakeReminders(allow: allow);
    await pumpBodyApp(
      tester,
      db,
      health: FakeHealthStore(),
      overrides: [checkInRemindersProvider.overrideWithValue(reminders)],
    );
    await _open(tester);
    return reminders;
  }

  testWidgets('Workouts focus without Wellness: no reminder rows', (
    tester,
  ) async {
    final reminders = await pump(tester, {WellnessPrefs.keyDailyCheckIn: true});
    expect(find.byKey(_checkIn), findsOneWidget);
    expect(find.byKey(_reminder), findsNothing);
    expect(find.byKey(_time), findsNothing);
    expect(reminders.permissionAsks, 0);
  });

  for (final (name, settings) in [
    ('Workouts + Wellness', {WellnessPrefs.keyEnabled: true}),
    ('Wellness focus', {AppFocus.key: AppFocus.wellness.name}),
  ]) {
    testWidgets('$name: off at 8:00 AM under the check-in, on once allowed', (
      tester,
    ) async {
      final reminders = await pump(tester, {
        ...settings,
        WellnessPrefs.keyDailyCheckIn: true,
      });
      expect(find.text('Check-in reminder'), findsOneWidget);
      expect(find.text('8:00 AM'), findsOneWidget);
      final top = tester.getTopLeft(find.byKey(_checkIn)).dy;
      expect(tester.getTopLeft(find.byKey(_reminder)).dy, greaterThan(top));

      await tapOn(tester, find.byKey(_reminder));
      expect(reminders.permissionAsks, 1);
      expect((await _stored(tester, db)).checkInReminder, isTrue);

      await tapOn(tester, find.byKey(_reminder));
      expect((await _stored(tester, db)).checkInReminder, isFalse);
    });
  }

  testWidgets('greyed while the daily check-in is off', (tester) async {
    final reminders = await pump(tester, {WellnessPrefs.keyEnabled: true});
    expect(find.text('Goes off while the daily check-in is on.'), findsOne);
    await tester.tap(find.byKey(_reminder), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(reminders.permissionAsks, 0);
    expect((await _stored(tester, db)).checkInReminder, isFalse);
  });

  testWidgets('a refused permission says where to allow it', (tester) async {
    await pump(tester, {
      WellnessPrefs.keyEnabled: true,
      WellnessPrefs.keyDailyCheckIn: true,
    }, allow: false);
    await tapOn(tester, find.byKey(_reminder));
    expect(find.textContaining('Notifications are off'), findsOneWidget);
    expect((await _stored(tester, db)).checkInReminder, isFalse);
  });

  testWidgets('the time is picked like the workout reminder\'s', (
    tester,
  ) async {
    await pump(tester, {
      WellnessPrefs.keyEnabled: true,
      WellnessPrefs.keyDailyCheckIn: true,
      WellnessPrefs.keyCheckInReminder: true,
    });
    await tapOn(tester, find.byKey(_time));
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect((await _stored(tester, db)).checkInReminderMinutes, 8 * 60);
  });
}
