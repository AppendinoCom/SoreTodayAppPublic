import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';

import '../../support/fake_health_store.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/under_bars.dart';
import '../../support/workout_builders.dart';
import '../body_weight/body_harness.dart';
import 'readiness_harness.dart';

// The Energy card and the stress line of the Wellness tab
// (docs/WELLNESS.md part 7). The clock is 9:00; the watch nights end at
// 7:00, so two hours awake: nothing taken for them.

const _card = Key('wellness_energy');

String _text(WidgetTester tester, Key key) =>
    tester.widget<Text>(find.byKey(key)).data!;

String? _chartLabel(WidgetTester tester) => tester
    .widget<Semantics>(find.byKey(const Key('stress_line_chart')))
    .properties
    .label;

int _number(WidgetTester tester, Key key) =>
    int.parse(_text(tester, key).replaceAll(RegExp('[^0-9]'), ''));

Future<void> _openWellness(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(FloatingTabBar),
      matching: find.text('Wellness'),
    ),
  );
  await tester.pumpAndSettle();
}

/// Opens the *i* and returns the Readiness it starts from.
Future<int> _openInfo(WidgetTester tester) async {
  await revealClear(tester, find.byKey(const Key('energy_info')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('energy_info')));
  await tester.pumpAndSettle();
  expect(find.byKey(const Key('energy_info_sheet')), findsOneWidget);
  return _number(tester, const Key('energy_info_readiness_value'));
}

/// This morning's session, logged before the clock's 9:00.
Future<void> _sessionToday(AppDatabase db) => WorkoutRepository(db).saveAll([
  workoutOn(DateTime(2026, 12, 5, 7, 30), {
    'press': [for (var i = 0; i < 5; i++) loggedSet(80, 8, index: i)],
    'squat': [for (var i = 0; i < 5; i++) loggedSet(100, 5, index: i)],
  }, id: 'today'),
]);

Future<void> _stressDays(AppDatabase db, List<int> answers) async {
  final repository = CheckInRepository(db);
  for (var i = 0; i < answers.length; i++) {
    final day = readinessToday.addDays(i - answers.length + 1);
    await repository.save(
      CheckIn(
        day: day,
        soreness: 2,
        rested: 4,
        stress: answers[i],
        answeredAt: day.at(8, 0),
      ),
    );
  }
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  testWidgets('with Readiness and a check-in: the stress answer takes its '
      'points', (tester) async {
    await wellnessOn(db, checkIn: true);
    await watchNights(db);
    await answerToday(db, stress: 4);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _openWellness(tester);
    expect(find.byKey(_card), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(_card), matching: find.text('Estimate')),
      findsOneWidget,
    );
    final now = _number(tester, const Key('energy_now'));
    final readiness = await _openInfo(tester);
    expect(now, readiness - 8);
    expect(find.text('answer 4: only 3 and up take points'), findsOneWidget);
    expect(_text(tester, const Key('energy_info_stress_value')), '−8.0');
    expect(_text(tester, const Key('energy_info_awake_value')), '0');
    expect(find.text('= $now'), findsOneWidget);
  });

  testWidgets('without a check-in: no stress term', (tester) async {
    await wellnessOn(db);
    await watchNights(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _openWellness(tester);
    final now = _number(tester, const Key('energy_now'));
    final readiness = await _openInfo(tester);
    expect(now, readiness);
    expect(find.text('no check-in today: nothing taken'), findsOneWidget);
    expect(_text(tester, const Key('energy_info_stress_value')), '0');
  });

  testWidgets('no Readiness: no Energy card', (tester) async {
    await wellnessOn(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _openWellness(tester);
    expect(find.byKey(_card), findsNothing);
  });

  testWidgets('before the session: Energy is the Readiness, and by tonight '
      'is lower', (tester) async {
    await wellnessOn(db);
    await watchNights(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _openWellness(tester);
    final now = _number(tester, const Key('energy_now'));
    final tonight = _number(tester, const Key('energy_tonight'));
    expect(tonight, lessThan(now));
    expect(find.textContaining('Starts at Readiness $now.'), findsOneWidget);
    expect(find.textContaining('at your usual bedtime'), findsOneWidget);
  });

  testWidgets('after the session: its Strain takes points', (tester) async {
    await wellnessOn(db);
    await watchNights(db);
    await _sessionToday(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _openWellness(tester);
    final now = _number(tester, const Key('energy_now'));
    final readiness = await _openInfo(tester);
    expect(now, lessThan(readiness));
    expect(find.textContaining('Strain 0 ×'), findsNothing);
    expect(
      _text(tester, const Key('energy_info_training_value')),
      startsWith('−'),
    );
  });

  testWidgets('the Energy switch off hides the card', (tester) async {
    await wellnessOn(db, more: {WellnessPrefs.keyEnergyShown: false});
    await watchNights(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _openWellness(tester);
    expect(find.byKey(const Key('wellness_dial_readiness')), findsOneWidget);
    expect(find.byKey(_card), findsNothing);
  });

  testWidgets('Wellness off: no tab, no Energy', (tester) async {
    await setPrefs(db, {WellnessPrefs.keyEnergyShown: true});
    await watchNights(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(
      find.descendant(
        of: find.byType(FloatingTabBar),
        matching: find.text('Wellness'),
      ),
      findsNothing,
    );
    expect(find.byKey(_card), findsNothing);
  });

  testWidgets('a past day has no Energy', (tester) async {
    await wellnessOn(db);
    await watchNights(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _openWellness(tester);
    expect(find.byKey(_card), findsOneWidget);
    await tester.tap(find.text('${readinessToday.addDays(-1).day}').first);
    await tester.pumpAndSettle();
    expect(find.byKey(_card), findsNothing);
  });

  group('the stress line', () {
    Future<void> showLine(WidgetTester tester) async {
      await pumpBodyApp(tester, db, health: FakeHealthStore());
      await _openWellness(tester);
      await tester.ensureVisible(find.byKey(const Key('wellness_stress_line')));
      await tester.pumpAndSettle();
    }

    testWidgets('one day: the line with one answer', (tester) async {
      await wellnessOn(db, checkIn: true);
      await _stressDays(db, [3]);
      await showLine(tester);
      expect(find.text('Stress, 14 days'), findsOneWidget);
      expect(
        find.text('average 3.0 · 1 calm, 5 very stressed'),
        findsOneWidget,
      );
      expect(_chartLabel(tester), 'Stress over 14 days: 1 answer, average 3.0');
    });

    testWidgets('many days: their average, gaps left out', (tester) async {
      await wellnessOn(db, checkIn: true);
      await _stressDays(db, [5, 5, 2, 3, 2, 2, 4, 3, 2, 2, 3, 2, 1, 2, 3, 2]);
      await showLine(tester);
      expect(
        find.text('average 2.4 · 1 calm, 5 very stressed'),
        findsOneWidget,
      );
      expect(
        _chartLabel(tester),
        'Stress over 14 days: 14 answers, average 2.4',
      );
    });

    testWidgets('the Check-in and stress switch off hides it', (tester) async {
      await wellnessOn(
        db,
        checkIn: true,
        more: {WellnessPrefs.keyCheckInShown: false},
      );
      await _stressDays(db, [2, 3]);
      await pumpBodyApp(tester, db, health: FakeHealthStore());
      await _openWellness(tester);
      expect(find.byKey(const Key('wellness_stress_line')), findsNothing);
    });
  });
}
