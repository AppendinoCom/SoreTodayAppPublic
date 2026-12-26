import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/health/health_log.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/cardio/cardio_entry.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../../support/fake_health_store.dart';
import '../../support/training_app.dart';
import '../body_weight/body_harness.dart';
import '../wellness/readiness_harness.dart';

/// Wellness focus, with the morning check-in on or off and any further
/// settings.
Future<void> wellnessFocus(
  AppDatabase db, {
  bool checkIn = true,
  Map<String, Object> more = const {},
}) => setPrefs(db, {
  AppFocus.key: AppFocus.wellness.name,
  WellnessPrefs.keyEnabled: true,
  WellnessPrefs.keyDailyCheckIn: checkIn,
  ...more,
});

/// The health store connected.
Future<void> connectHealth(AppDatabase db) =>
    HealthLog(db).enable(trainingNow.subtract(const Duration(days: 30)));

const _run = Exercise(
  id: 'lib.0685',
  name: 'Run',
  primaryMuscles: ['Cardio'],
  libraryId: '0685',
  inputMode: SetInputMode.distance,
  source: ExerciseSource.library,
);

/// A run this morning, imported from Apple Health: 5.2 km in 32 minutes.
Future<void> importedRun(AppDatabase db) async {
  await ExerciseRepository(db).saveAll(const [_run]);
  final start = trainingNow.subtract(const Duration(hours: 2));
  await WorkoutRepository(db).saveAll([
    cardioEntryWorkout(
      CardioEntry(
        modality: CardioModality.outdoorRun,
        start: start,
        seconds: 32 * 60,
        meters: 5200,
      ),
      id: 'hk-run',
      name: 'Run',
      exerciseId: _run.id,
    ),
  ]);
  await HealthLog(db).mark(HealthRecordKind.workoutImported, 'hk-run', start);
}

/// The whole app on Today, the health store faked.
Future<void> pumpWellnessToday(WidgetTester tester, AppDatabase db) =>
    pumpBodyApp(tester, db, health: FakeHealthStore());

/// The cards of Today in Wellness focus, top to bottom, by their keys.
List<String> todayCards(WidgetTester tester) {
  final column = tester.widget<Column>(find.byKey(const Key('wellness_today')));
  return [
    for (final child in column.children)
      if (child is Padding)
        switch (child.child) {
          final Widget card? when card.key is ValueKey<String> =>
            (card.key! as ValueKey<String>).value,
          final Widget card? => card.runtimeType.toString(),
          null => '',
        },
  ];
}
