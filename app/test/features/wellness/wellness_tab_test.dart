import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/settings/wellness_prefs.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';

import '../../support/fake_health_store.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/workout_builders.dart';
import '../body_weight/body_harness.dart';

Finder _tab(String label) => find.descendant(
  of: find.byType(FloatingTabBar),
  matching: find.text(label),
);

Future<void> _on(AppDatabase db, [Map<String, Object> more = const {}]) async {
  final settings = SettingsRepository(db);
  await settings.put(WellnessPrefs.keyEnabled, true);
  for (final entry in more.entries) {
    await settings.put(entry.key, entry.value);
  }
}

/// Yesterday's pull session: rows tire the back and biceps.
Future<void> _yesterday(AppDatabase db) => WorkoutRepository(db).saveAll([
  workoutOn(DateTime(2026, 12, 4, 17), {
    'curl': [for (var i = 0; i < 6; i++) loggedSet(15, 10, index: i)],
  }, id: 'yesterday'),
]);

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  testWidgets('Wellness off: four tabs and no soreness card', (tester) async {
    await _yesterday(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(_tab('Wellness'), findsNothing);
    expect(_tab('Exercises'), findsNothing);
    expect(_tab('Profile'), findsOneWidget);
    expect(find.byKey(const Key('today_soreness')), findsNothing);
  });

  testWidgets('Wellness on: five tabs and the soreness card on Today', (
    tester,
  ) async {
    await _on(db);
    await _yesterday(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(_tab('Wellness'), findsOneWidget);
    expect(find.byKey(const Key('today_soreness')), findsOneWidget);
    expect(find.textContaining('Recovering: Biceps'), findsOneWidget);
    expect(find.byKey(const ValueKey('week_strip_recovery')), findsNothing);
  });

  testWidgets('the Soreness switch off hides the card', (tester) async {
    await _on(db, {WellnessPrefs.keySorenessOnToday: false});
    await _yesterday(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(const Key('today_soreness')), findsNothing);
  });

  testWidgets('the tab: Strain, training load, recovery and the card that '
      'says what connecting adds', (tester) async {
    await _on(db);
    await _yesterday(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await openTab(tester, 'Wellness');
    expect(find.byKey(const Key('wellness_dial_strain')), findsOneWidget);
    // Not connected: no Readiness or Sleep dial, the connect card instead.
    expect(find.byKey(const Key('wellness_dial_readiness')), findsNothing);
    expect(find.byKey(const Key('wellness_connect')), findsOneWidget);
    expect(find.byKey(const Key('wellness_training_load')), findsOneWidget);
    // Under four weeks of log: still calibrating.
    expect(find.text('Calibrating'), findsOneWidget);
    expect(find.text('Muscle recovery'), findsOneWidget);
    // No stored wellness day and no weigh-in: no biomarkers.
    expect(find.byKey(const Key('wellness_biomarkers')), findsNothing);
  });

  testWidgets('a switched-off card is not on the tab', (tester) async {
    await _on(db, {
      WellnessPrefs.keyTrainingLoadShown: false,
      WellnessPrefs.keyMuscleRecoveryShown: false,
    });
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await openTab(tester, 'Wellness');
    expect(find.byKey(const Key('wellness_dial_strain')), findsNothing);
    expect(find.byKey(const Key('wellness_training_load')), findsNothing);
    expect(find.text('Muscle recovery'), findsNothing);
  });

  testWidgets('Strain and load lists the day with its points', (tester) async {
    await _on(db);
    await _yesterday(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await openTab(tester, 'Wellness');
    await tester.tap(find.byKey(const Key('wellness_day_2026-12-04')));
    await tester.pumpAndSettle();
    expect(find.text('18 points'), findsOneWidget);
    await tester.tap(find.byKey(const Key('wellness_dial_strain')));
    await tester.pumpAndSettle();
    expect(find.text('Strain and load'), findsOneWidget);
    // The title starts below the back button, not under it.
    expect(
      tester.getTopLeft(find.text('Strain and load')).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.byType(BackButton)).dy),
    );
    expect(find.text('6 hard sets × 3'), findsOneWidget);
    expect(find.text('= 18'), findsOneWidget);
    // Fewer than 6 training days in 6 weeks: the default scale.
    expect(find.byKey(const Key('strain_scale_line')), findsOneWidget);
    expect(find.textContaining('a scale of 75'), findsOneWidget);
  });

  testWidgets('the exercise library opens from Profile', (tester) async {
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await openTab(tester, 'Profile');
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings_exercises')),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const Key('settings_exercises')));
    await tester.pumpAndSettle();
    expect(find.text('Bench Press'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings_exercises')), findsOneWidget);
  });
}
