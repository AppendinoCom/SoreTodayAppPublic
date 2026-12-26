import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/prefs_provider.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/week_plan_repository.dart';
import 'package:soretoday/data/workout_reminders.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/week_plan/week_plan.dart';
import 'package:soretoday/features/week_plan/week_plan.dart';

import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import 'week_harness.dart';
import '../../support/under_bars.dart';

/// The texts the flow looks for.
const _texts = (
  settings: 'Profile',
  reminder: 'Workout reminder',
  denied:
      'Notifications are off for Sore Today. Allow them in the system '
      'settings.',
  keepAwake: 'Keep the screen on',
);

Future<AppPrefs> _prefs(AppDatabase db) async =>
    AppPrefs.fromMap(await SettingsRepository(db).all());

Future<void> _openSettings(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byType(FloatingTabBar),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
  // The reminders are far down the list, which builds rows as they come.
  await scrollClear(
    tester,
    find.byKey(const Key('settings_keep_awake')),
    300,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  testWidgets('the reminder asks for permission only when turned on ', (
    tester,
  ) async {
    final reminders = FakeReminders();
    await pumpWeekApp(tester, db, reminders: reminders);
    await _openSettings(tester, _texts.settings);
    expect(reminders.permissionAsks, 0);
    expect((await _prefs(db)).workoutReminder, isFalse);

    await tapOn(tester, find.byKey(const Key('settings_workout_reminder')));
    expect(reminders.permissionAsks, 1);
    expect((await _prefs(db)).workoutReminder, isTrue);

    await tapOn(tester, find.byKey(const Key('settings_workout_reminder')));
    expect(reminders.permissionAsks, 1);
    expect((await _prefs(db)).workoutReminder, isFalse);

    // The screen stays on by default; the lifter can say no.
    expect((await _prefs(db)).keepScreenAwake, isTrue);
    await tapOn(tester, find.text(_texts.keepAwake));
    expect((await _prefs(db)).keepScreenAwake, isFalse);
    await closeApp(tester);
  });

  testWidgets('a refused permission leaves the reminder off', (tester) async {
    final reminders = FakeReminders(allow: false);
    await pumpWeekApp(tester, db, reminders: reminders);
    await _openSettings(tester, _texts.settings);
    await tapOn(tester, find.text(_texts.reminder));
    expect(find.text(_texts.denied), findsOneWidget);
    expect((await _prefs(db)).workoutReminder, isFalse);
    await closeApp(tester);
  });

  group('keepWorkoutReminderCurrent', () {
    late FakeReminders reminders;
    late ProviderContainer container;

    setUp(() {
      reminders = FakeReminders();
      container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => trainingNow),
          workoutRemindersProvider.overrideWithValue(reminders),
        ],
      );
      addTearDown(container.dispose);
    });

    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await pumpEventQueue();
      }
    }

    test('sets nothing while off, then the planned days once on', () async {
      await saveRoutine(db, upperRoutine);
      await WeekPlanRepository(db)
          .savePlan(const WeekPlan({1: 'r.upper', 6: 'r.upper'}));
      keepWorkoutReminderCurrent(container);
      await settle();
      expect((reminders.scheduled, reminders.cancels), (null, 0));

      await container
          .read(prefsProvider.notifier)
          .set(AppPrefs.keyWorkoutReminder, true);
      await settle();
      // Saturday 5 December at 9:00: today at 18:00 and Monday.
      expect(reminders.scheduled, [
        DateTime(2026, 12, 5, 18),
        DateTime(2026, 12, 7, 18),
      ]);
      expect(reminders.title, 'Time to train');

      // Starting today's workout takes today's reminder back.
      await WorkoutRepository(db)
          .start(plan: upperRoutine, routineId: 'r.upper', at: trainingNow);
      await settle();
      expect(reminders.scheduled, [DateTime(2026, 12, 7, 18)]);
    });

    test('a followed program reminds by its schedule', () async {
      final programs = ProgramRepository(db);
      await programs.save(
        const Program(
          id: 'p',
          name: 'Min-Max',
          days: [Routine(id: 'd1', name: 'Push')],
          schedule: [ScheduleEntry(weekday: 2, dayId: 'd1')],
        ),
      );
      await programs.activate('p', cycle: 1, at: DateTime(2026, 11, 20));
      await SettingsRepository(db).put(AppPrefs.keyWorkoutReminder, true);
      keepWorkoutReminderCurrent(container);
      await settle();
      expect(reminders.scheduled, [DateTime(2026, 12, 8, 18)]);
    });
  });
}
