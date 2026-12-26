import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/body_measurement_repository.dart';
import 'package:soretoday/data/body_weight_repository.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/health/health_log.dart';
import 'package:soretoday/data/health/health_sync.dart';
import 'package:soretoday/data/health/health_workout_importer.dart';
import 'package:soretoday/data/history_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/cardio/cardio_catalogue.dart';
import 'package:soretoday/domain/cardio/cardio_entry.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/health/health_store.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';

import '../../support/fake_health_store.dart';
import '../../support/test_database.dart';

/// Where an imported workout came from travels with it: the mark is on the
/// synced workout, not only in this device's health log.
void main() {
  late AppDatabase db;
  late FakeHealthStore store;
  late HealthLog log;
  late HealthSync sync;
  final now = DateTime(2026, 12, 8, 18);
  final start = DateTime(2026, 12, 8, 7);

  final sample = HealthWorkoutSample(
    sampleId: 'hk-1',
    type: HealthWorkoutType.running,
    start: start,
    end: start.add(const Duration(minutes: 31)),
    meters: 5200,
    fromThisApp: false,
  );

  Future<List<Workout>> logged() => HistoryRepository(db).workouts();

  setUp(() async {
    db = testDatabase();
    store = FakeHealthStore();
    log = HealthLog(db);
    sync = HealthSync(
      store: store,
      log: log,
      history: HistoryRepository(db),
      exercises: ExerciseRepository(db),
      bodyWeights: BodyWeightRepository(db),
      measurements: BodyMeasurementRepository(db),
      clock: () => now,
      workoutImporter: HealthWorkoutImporter(
        store: store,
        log: log,
        history: HistoryRepository(db),
        workouts: WorkoutRepository(db),
        exercises: ExerciseRepository(db),
        ensureExercise: (id) => ExerciseRepository(db).restoreAll([
          Exercise(id: id, name: id, inputMode: SetInputMode.distance),
        ]),
        clock: () => now,
        newWorkoutId: countingIds(),
        heartZones: () async => null,
      ),
    );
    await log.enable(DateTime(2026, 12, 7, 9));
  });
  tearDown(() => db.close());

  test('an imported run is marked with the store it came from', () async {
    store.storedWorkouts.add(sample);
    await sync.run();
    expect((await logged()).single.importedFrom, importedFromAppleHealth);
  });

  test('on Android the mark is Health Connect', () async {
    store
      ..origin = importedFromHealthConnect
      ..storedWorkouts.add(sample);
    await sync.run();
    expect((await logged()).single.importedFrom, importedFromHealthConnect);
  });

  test('a run imported before the mark existed gets it on the next pass, '
      'so it syncs', () async {
    final id = 'old-import';
    final exerciseId = cardioExerciseId(CardioModality.outdoorRun);
    await ExerciseRepository(db).restoreAll([
      Exercise(id: exerciseId, name: 'Run', inputMode: SetInputMode.distance),
    ]);
    await WorkoutRepository(db).saveAll([
      cardioEntryWorkout(
        CardioEntry(
          modality: CardioModality.outdoorRun,
          start: start,
          seconds: 31 * 60,
          meters: 5200,
        ),
        id: id,
        name: 'Run',
        exerciseId: exerciseId,
      ),
    ]);
    await log.mark(HealthRecordKind.workoutWritten, id, now);
    await log.mark(HealthRecordKind.workoutImported, id, now);
    await sync.run();
    expect((await logged()).single.importedFrom, importedFromAppleHealth);
  });

  test('a second device: the import arrives by sync and the same run is in '
      'its own store; it is neither imported again nor written back', () async {
    final exerciseId = cardioExerciseId(CardioModality.outdoorRun);
    await ExerciseRepository(db).restoreAll([
      Exercise(id: exerciseId, name: 'Run', inputMode: SetInputMode.distance),
    ]);
    // What the first device imported and synced, unknown to this device's
    // own health log.
    await WorkoutRepository(db).saveAll([
      cardioEntryWorkout(
        CardioEntry(
          modality: CardioModality.outdoorRun,
          start: start,
          seconds: 31 * 60,
          meters: 5200,
        ),
        id: 'from-phone-1',
        name: 'Run',
        exerciseId: exerciseId,
        importedFrom: importedFromAppleHealth,
      ),
    ]);
    store.storedWorkouts.add(sample);
    await sync.run();
    await sync.run();
    final workouts = await logged();
    expect(workouts.map((w) => w.id), ['from-phone-1']);
    expect(store.workouts, isEmpty, reason: 'another app wrote it already');
  });
}
