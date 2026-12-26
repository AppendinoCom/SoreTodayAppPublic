import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';

import '../../support/fake_health_store.dart';
import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/workout_builders.dart';
import '../body_weight/body_harness.dart';

final _today = CalendarDay.of(trainingNow);
const _card = Key('today_check_in');
const _sheet = Key('check_in_sheet');
const _save = Key('check_in_save');

Future<void> _prefs(AppDatabase db, Map<String, Object> values) async {
  final settings = SettingsRepository(db);
  for (final entry in values.entries) {
    await settings.put(entry.key, entry.value);
  }
}

Future<void> _checkInOn(AppDatabase db) => _prefs(db, {
  WellnessPrefs.keyEnabled: true,
  WellnessPrefs.keyDailyCheckIn: true,
});

/// Yesterday's pull session: the biceps still recover today.
Future<void> _yesterday(AppDatabase db) => WorkoutRepository(db).saveAll([
  workoutOn(DateTime(2026, 12, 4, 17), {
    'curl': [for (var i = 0; i < 6; i++) loggedSet(15, 10, index: i)],
  }, id: 'yesterday'),
]);

/// Last night as the health store gave it.
Future<void> _watchNight(AppDatabase db) => WellnessRepository(db).put(
  WellnessDay(
    day: _today,
    sleep: NightSleep(
      start: _today.addDays(-1).at(23, 0),
      end: _today.at(7, 0),
      asleepFrom: _today.addDays(-1).at(23, 10),
      asleepTo: _today.at(7, 0),
      asleepMinutes: 450,
      inBedMinutes: 480,
      awakeMinutes: 30,
      awakenings: 1,
      hasStages: false,
    ),
    nightHr: 54,
    hrv: 50,
  ),
  trainingNow,
);

Future<void> _tap(WidgetTester tester, Finder finder) => tapOn(tester, finder);

Future<void> _answer(
  WidgetTester tester,
  int soreness,
  int rested,
  int s,
) async {
  await _tap(tester, find.byKey(ValueKey('ci_soreness_$soreness')));
  await _tap(tester, find.byKey(ValueKey('ci_rested_$rested')));
  await _tap(tester, find.byKey(ValueKey('ci_stress_$s')));
}

FilledButton _saveButton(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byKey(_save));

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  testWidgets('unanswered: Today asks, the sheet saves after the third '
      'answer, and the card goes', (tester) async {
    await _checkInOn(db);
    await _yesterday(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(_card), findsOneWidget);
    expect(find.text('How do you feel this morning?'), findsOneWidget);
    // The night is asked too: no "Three questions" in the corner.
    expect(find.text('Three questions'), findsNothing);

    await _tap(tester, find.byKey(const Key('check_in_open')));
    expect(find.byKey(_sheet), findsOneWidget);
    expect(find.text('Morning check-in'), findsOneWidget);
    // No night from a watch: the night is asked too.
    expect(find.byKey(const Key('check_in_bedtime')), findsOneWidget);
    expect(_saveButton(tester).onPressed, isNull);
    await _tap(tester, find.byKey(const ValueKey('ci_soreness_2')));
    await _tap(tester, find.byKey(const ValueKey('ci_rested_4')));
    expect(_saveButton(tester).onPressed, isNull);
    await _tap(tester, find.byKey(const ValueKey('ci_stress_2')));
    expect(_saveButton(tester).onPressed, isNotNull);
    await _tap(tester, find.byKey(_save));

    expect(find.byKey(_sheet), findsNothing);
    expect(find.byKey(_card), findsNothing);
    final stored = await CheckInRepository(db).forDay(_today);
    expect([stored!.soreness, stored.rested, stored.stress], [2, 4, 2]);
    expect(stored.hasNight, isFalse);
    // The soreness line carries the answer; no score anywhere.
    expect(find.text('You said 2 of 5 this morning'), findsOneWidget);
  });

  testWidgets('with a watch night the sheet asks only the three', (
    tester,
  ) async {
    await _checkInOn(db);
    await _watchNight(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    // A watch number is never hidden (§3.3): the Readiness card carries
    // Check in, and the check-in card steps aside.
    expect(find.byKey(_card), findsNothing);
    await _tap(tester, find.byKey(const Key('today_readiness_check_in')));
    expect(find.byKey(const Key('check_in_bedtime')), findsNothing);
    expect(find.text('Soreness'), findsOneWidget);
    // The store has HRV and night heart rate: nothing to type.
    expect(find.byKey(const Key('check_in_heart_open')), findsNothing);
  });

  testWidgets('the check-in off, or Wellness off: no card', (tester) async {
    await _prefs(db, {WellnessPrefs.keyEnabled: true});
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(_card), findsNothing);

    await _prefs(db, {
      WellnessPrefs.keyEnabled: false,
      WellnessPrefs.keyDailyCheckIn: true,
    });
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(_card), findsNothing);
  });

  testWidgets('Not today puts the card away for today', (tester) async {
    await _checkInOn(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _tap(tester, find.byKey(const Key('check_in_skip')));
    expect(find.byKey(_card), findsNothing);
    final prefs = AppPrefs.fromMap(await SettingsRepository(db).all());
    expect(prefs.wellness.checkInSkipped, {_today.toIso()});
    expect(await CheckInRepository(db).all(), isEmpty);
  });

  testWidgets('answered: the Wellness tab shows the answers, and Change '
      'opens them in the sheet', (tester) async {
    await _checkInOn(db);
    await CheckInRepository(db).save(
      CheckIn(
        day: _today,
        soreness: 3,
        rested: 4,
        stress: 2,
        answeredAt: trainingNow.subtract(const Duration(hours: 1)),
        bedtime: const ClockTime(23, 0),
        wakeTime: const ClockTime(6, 0),
        sleepQuality: 4,
      ),
    );
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(_card), findsNothing);
    await openTab(tester, 'Wellness');
    final answers = find.byKey(const Key('wellness_check_in_answers'));
    await tester.ensureVisible(answers);
    expect(find.text("This morning's check-in"), findsOneWidget);
    expect(find.byKey(const Key('wellness_check_in')), findsNothing);
    expect(
      find.descendant(
        of: answers,
        matching: find.textContaining('7 h 00 min in bed'),
      ),
      findsOneWidget,
    );

    await _tap(tester, find.byKey(const Key('check_in_change')));
    expect(find.text("Today's check-in"), findsOneWidget);
    // The logged night stays to change.
    expect(find.byKey(const Key('check_in_bedtime')), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('ci_soreness_1')));
    await _tap(tester, find.byKey(_save));
    expect((await CheckInRepository(db).forDay(_today))!.soreness, 1);
  });

  testWidgets('a past day without one offers Add check-in on the tab', (
    tester,
  ) async {
    await _checkInOn(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await openTab(tester, 'Wellness');
    expect(find.byKey(const Key('wellness_check_in')), findsOneWidget);
    final yesterday = _today.addDays(-1);
    await _tap(tester, find.byKey(Key('wellness_day_${yesterday.toIso()}')));
    expect(find.text('Add check-in'), findsOneWidget);
    expect(find.text('How did you feel on Friday morning?'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('check_in_open')));
    await _answer(tester, 1, 5, 1);
    await _tap(tester, find.byKey(_save));
    expect((await CheckInRepository(db).forDay(yesterday))!.rested, 5);
    expect(find.text("That morning's check-in"), findsOneWidget);
  });

  testWidgets('a very short night asks Is that right? first', (tester) async {
    await _checkInOn(db);
    await CheckInRepository(db).save(
      CheckIn(
        day: _today,
        soreness: 2,
        rested: 2,
        stress: 2,
        answeredAt: trainingNow,
        bedtime: const ClockTime(23, 20),
        wakeTime: const ClockTime(23, 50),
        sleepQuality: 3,
      ),
    );
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await openTab(tester, 'Wellness');
    await _tap(tester, find.byKey(const Key('check_in_change')));
    await _tap(tester, find.byKey(const ValueKey('ci_rested_3')));
    await _tap(tester, find.byKey(_save));
    expect(find.text('Is that right?'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('check_in_confirm_change')));
    expect(find.byKey(_sheet), findsOneWidget);
    expect((await CheckInRepository(db).forDay(_today))!.rested, 2);

    await _tap(tester, find.byKey(_save));
    await _tap(tester, find.byKey(const Key('check_in_confirm_save')));
    expect(find.byKey(_sheet), findsNothing);
    expect((await CheckInRepository(db).forDay(_today))!.rested, 3);
  });

  testWidgets('a typed heart rate out of range keeps Save off', (tester) async {
    await _checkInOn(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _tap(tester, find.byKey(const Key('check_in_open')));
    await _answer(tester, 2, 3, 2);
    await _tap(tester, find.byKey(const Key('check_in_heart_open')));
    await tester.enterText(find.byKey(const Key('check_in_resting_hr')), '20');
    await tester.pumpAndSettle();
    expect(_saveButton(tester).onPressed, isNull);
    await tester.enterText(find.byKey(const Key('check_in_resting_hr')), '52');
    await tester.pumpAndSettle();
    expect(_saveButton(tester).onPressed, isNotNull);
    await _tap(tester, find.byKey(_save));
    expect((await CheckInRepository(db).forDay(_today))!.restingHr, 52);
  });

  for (final h24 in [false, true]) {
    testWidgets('times follow the phone\'s ${h24 ? '24' : '12'}-hour '
        'setting on the answers, in the sheet and on Biomarkers', (
      tester,
    ) async {
      tester.platformDispatcher.alwaysUse24HourFormatTestValue = h24;
      addTearDown(tester.platformDispatcher.clearAlwaysUse24HourTestValue);
      await _checkInOn(db);
      await _watchNight(db);
      await CheckInRepository(db).save(
        CheckIn(
          day: _today,
          soreness: 3,
          rested: 4,
          stress: 2,
          answeredAt: trainingNow.subtract(const Duration(hours: 1)),
          bedtime: const ClockTime(23, 15),
          wakeTime: const ClockTime(6, 50),
          sleepQuality: 4,
        ),
      );
      await pumpBodyApp(tester, db, health: FakeHealthStore());
      await openTab(tester, 'Wellness');
      await tester.ensureVisible(
        find.byKey(const Key('wellness_check_in_answers')),
      );
      expect(
        find.textContaining(
          h24
              ? 'Logged night 23:15 – 06:50, 7 h 35 min in bed'
              : 'Logged night 11:15 pm – 6:50 am, 7 h 35 min in bed',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          h24 ? 'Last night 23:00 – 07:00' : 'Last night 11:00 pm – 7:00 am',
        ),
        findsOneWidget,
      );

      await _tap(tester, find.byKey(const Key('check_in_change')));
      final bedtime = find.byKey(const Key('check_in_bedtime'));
      expect(
        find.descendant(
          of: bedtime,
          matching: find.text(h24 ? '23:15' : '11:15 pm'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('check_in_wake')),
          matching: find.text(h24 ? '06:50' : '6:50 am'),
        ),
        findsOneWidget,
      );
    });
  }
}
