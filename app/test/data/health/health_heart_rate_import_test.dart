import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/health/health_log.dart';
import 'package:soretoday/data/health/health_workout_importer.dart';
import 'package:soretoday/data/history_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/cardio/cardio_catalogue.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/heart_zones.dart';
import 'package:soretoday/domain/health/health_store.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';

import '../../support/fake_health_store.dart';
import '../../support/test_database.dart';

final _zones = HeartZones(const [120, 140, 160, 180]);

void main() {
  late AppDatabase db;
  late FakeHealthStore store;
  late HealthLog log;
  late HealthWorkoutImporter importer;
  final now = DateTime(2026, 12, 8, 18);
  final start = DateTime(2026, 12, 8, 7);
  final end = DateTime(2026, 12, 8, 7, 40);

  HealthWorkoutSample run({bool indoor = false}) => HealthWorkoutSample(
    sampleId: 'hk-1',
    type: HealthWorkoutType.running,
    start: start,
    end: end,
    meters: 8000,
    fromThisApp: false,
    indoor: indoor,
  );

  /// A reading every 10 s: the first 10 minutes at 130 bpm (zone 2), the
  /// rest at 170 (zone 4).
  void readings() {
    for (var t = 0; t < 40 * 60; t += 10) {
      store.heartRateSamples.add(
        HeartRateSample(start.add(Duration(seconds: t)), t < 600 ? 130 : 170),
      );
    }
  }

  Future<List<Workout>> logged() => HistoryRepository(db).workouts();

  setUp(() {
    db = testDatabase();
    store = FakeHealthStore();
    log = HealthLog(db);
    importer = HealthWorkoutImporter(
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
      heartZones: () async => _zones,
    );
  });

  tearDown(() => db.close());

  test('an imported run keeps its heart rate and time in zones', () async {
    store.storedWorkouts.add(run());
    readings();
    await importer.run();
    final cardio = (await logged()).single.exercises.single.sets.single.cardio!;
    expect(cardio.heartRate, 160);
    expect(cardio.maxHeartRate, 170);
    expect(cardio.zoneSeconds, [0, 600, 0, 1800, 0]);
  });

  test('without readings it comes in as before, without heart rate', () async {
    store.storedWorkouts.add(run());
    await importer.run();
    final set = (await logged()).single.exercises.single.sets.single;
    expect(set.cardio, isNull);
    expect(set.meters, 8000);
  });

  test('a run the store marks indoor comes in as a treadmill run', () async {
    store.storedWorkouts.add(run(indoor: true));
    await importer.run();
    expect(
      (await logged()).single.exercises.single.exerciseId,
      cardioExerciseId(CardioModality.treadmill),
    );
  });

  test('a run imported before its readings could be read gets them on the '
      'next pass, once and without a second workout', () async {
    store.storedWorkouts.add(run());
    await importer.run();
    readings();
    await importer.run();
    final workouts = await logged();
    expect(workouts, hasLength(1));
    final sets = workouts.single.exercises.single.sets;
    expect(sets, hasLength(1));
    expect(sets.single.cardio!.zoneSeconds, [0, 600, 0, 1800, 0]);
    expect(sets.single.meters, 8000);
    final reads = store.heartRateReads;
    await importer.run();
    expect(store.heartRateReads, reads, reason: 'nothing left to fill');
  });
}
