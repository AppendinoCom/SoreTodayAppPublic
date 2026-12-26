import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/health/health_providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/wellness/check_in_reminders.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../../support/app_harness.dart';
import '../../support/fake_health_store.dart';
import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../week_plan/week_harness.dart';

Finder _key(String value) => find.byKey(ValueKey(value));

/// O5 carries the check-in reminder switch, off by default, in both paths
/// that reach it (docs/APP_FOCUS.md 2.3, decision 1).
void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<WellnessPrefs> stored() async =>
      AppPrefs.fromMap(await SettingsRepository(db).all()).wellness;

  Future<void> toCheckIn(
    WidgetTester tester,
    FakeReminders reminders, {
    required bool wellnessFocus,
  }) async {
    await pumpApp(
      tester,
      db,
      firstStart: true,
      overrides: [
        healthStoreProvider.overrideWithValue(FakeHealthStore()),
        checkInRemindersProvider.overrideWithValue(reminders),
      ],
    );
    await tapOn(tester, _key('ob_language_continue'));
    await tapOn(tester, _key('ob_begin'));
    if (wellnessFocus) {
      await tapOn(tester, _key('focus_card_wellness'));
      await tapOn(tester, _key('ob_focus_continue'));
    } else {
      await tapOn(tester, _key('focus_card_workouts'));
      await tapOn(tester, _key('focus_wellness_switch'));
      await tapOn(tester, _key('ob_focus_continue'));
      for (var i = 0; i < 4; i++) {
        await tapOn(tester, _key('ob_skip'));
      }
    }
    await tapOn(tester, _key('wg_connect_skip'));
    expect(find.text('Check in each morning'), findsOneWidget);
  }

  bool switchOn(WidgetTester tester) =>
      tester.widget<Switch>(_key('ob_check_in_reminder')).value;

  for (final wellnessFocus in [true, false]) {
    final path = wellnessFocus ? 'Wellness' : 'Workouts + Wellness';

    testWidgets('$path: off at 8:00 AM, on once allowed', (tester) async {
      final reminders = FakeReminders();
      await toCheckIn(tester, reminders, wellnessFocus: wellnessFocus);
      expect(find.text('Remind me at 8:00 AM'), findsOneWidget);
      expect(
        find.text("One notification while today's check-in is open."),
        findsOneWidget,
      );
      expect(switchOn(tester), isFalse);
      expect(reminders.permissionAsks, 0);

      await tapOn(tester, _key('ob_check_in_reminder'));
      expect(reminders.permissionAsks, 1);
      expect(switchOn(tester), isTrue);
      expect((await stored()).checkInReminder, isTrue);

      await tapOn(tester, _key('wg_check_in_on'));
      final prefs = await stored();
      expect((prefs.dailyCheckIn, prefs.checkInReminder), (true, true));
    });
  }

  testWidgets('a refused permission leaves it off without an error', (
    tester,
  ) async {
    final reminders = FakeReminders(allow: false);
    await toCheckIn(tester, reminders, wellnessFocus: true);
    await tapOn(tester, _key('ob_check_in_reminder'));
    expect(reminders.permissionAsks, 1);
    expect(switchOn(tester), isFalse);
    expect((await stored()).checkInReminder, isFalse);
    expect(find.textContaining('Notifications are off'), findsNothing);
  });

  testWidgets('Workouts alone never reaches O5', (tester) async {
    final reminders = FakeReminders();
    await pumpApp(
      tester,
      db,
      firstStart: true,
      overrides: [checkInRemindersProvider.overrideWithValue(reminders)],
    );
    await tapOn(tester, _key('ob_language_continue'));
    await tapOn(tester, _key('ob_begin'));
    await tapOn(tester, _key('focus_card_workouts'));
    await tapOn(tester, _key('ob_focus_continue'));
    // Every training question, then history and the first workout.
    for (var i = 0; i < 10 && _key('ob_skip').evaluate().isNotEmpty; i++) {
      expect(_key('ob_check_in_reminder'), findsNothing);
      await tapOn(tester, _key('ob_skip'));
    }
    expect(_key('ob_check_in_reminder'), findsNothing);
    expect(reminders.permissionAsks, 0);
  });
}
