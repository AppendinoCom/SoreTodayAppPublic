import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/body_measurement_repository.dart';
import 'package:soretoday/data/body_weight_repository.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/health/health_body_importer.dart';
import 'package:soretoday/data/health/health_body_repository.dart';
import 'package:soretoday/data/health/health_log.dart';
import 'package:soretoday/data/health/health_sync.dart';
import 'package:soretoday/data/health/health_workout_importer.dart';
import 'package:soretoday/data/history_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/body/measurement.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/health/health_store.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../../support/fake_health_store.dart';
import '../../support/test_database.dart';
import '../../support/workout_builders.dart';

void main() {
  late AppDatabase db;
  late FakeHealthStore store;
  late HealthLog log;
  late HealthSync sync;
  late BodyWeightRepository weights;
  var now = DateTime(2026, 12, 8, 18);

  setUp(() async {
    db = testDatabase();
    store = FakeHealthStore();
    log = HealthLog(db);
    weights = BodyWeightRepository(db);
    now = DateTime(2026, 12, 8, 18);
    sync = HealthSync(
      store: store,
      log: log,
      history: HistoryRepository(db),
      exercises: ExerciseRepository(db),
      bodyWeights: weights,
      measurements: BodyMeasurementRepository(db),
      clock: () => now,
      bodyImporter: HealthBodyImporter(
        store: store,
        log: log,
        samples: HealthBodyRepository(db),
        weighIns: BodyWeightRepository(db),
        clock: () => now,
      ),
      workoutImporter: HealthWorkoutImporter(
        store: store,
        log: log,
        history: HistoryRepository(db),
        workouts: WorkoutRepository(db),
        exercises: ExerciseRepository(db),
        ensureExercise: (id) => ExerciseRepository(db).restoreAll([
          Exercise(
            id: id,
            name: 'Outdoor Run',
            inputMode: SetInputMode.distance,
          ),
        ]),
        clock: () => now,
        newWorkoutId: countingIds(),
        heartZones: () async => null,
      ),
    );
    await ExerciseRepository(db).restoreAll(const [
      Exercise(id: 'squat', name: 'Back Squat'),
      Exercise(
        id: 'run',
        name: 'Treadmill Run',
        inputMode: SetInputMode.distance,
      ),
    ]);
  });
  tearDown(() => db.close());

  Future<void> finished(String id, DateTime day, String exercise) =>
      WorkoutRepository(db).saveAll([
        workoutOn(
          day,
          {
            exercise: [loggedSet(100, 5)],
          },
          id: id,
          lasted: const Duration(minutes: 50),
        ),
      ]);

  test('nothing happens while the integration is off', () async {
    await finished('w1', DateTime(2026, 12, 8), 'squat');
    await sync.run();
    expect(store.workouts, isEmpty);
    expect(await sync.readiness(), isA<ReadinessInputs>());
    expect((await sync.readiness()).isEmpty, isTrue);
  });

  test('workouts finished since the switch went on are written once', () async {
    await finished('old', DateTime(2026, 12, 1), 'squat');
    await log.enable(DateTime(2026, 12, 7, 9));
    await finished('w1', DateTime(2026, 12, 8), 'squat');
    await finished('w2', DateTime(2026, 12, 7), 'run');
    await sync.run();
    await sync.run();
    expect(
      {for (final w in store.workouts) w.id: w.type},
      {'w1': HealthWorkoutType.strength, 'w2': HealthWorkoutType.running},
    );
    final w1 = store.workouts.firstWhere((w) => w.id == 'w1');
    expect(w1.end.difference(w1.start), const Duration(minutes: 50));
  });

  test('a run of another app comes in once and never goes back out', () async {
    await log.enable(DateTime(2026, 12, 7, 9));
    store.storedWorkouts.add(
      HealthWorkoutSample(
        sampleId: 'hk-1',
        type: HealthWorkoutType.running,
        start: DateTime(2026, 12, 8, 7),
        end: DateTime(2026, 12, 8, 7, 31),
        meters: 5200,
        fromThisApp: false,
      ),
    );
    await sync.run();
    await sync.run();
    final workouts = await HistoryRepository(db).workouts();
    final run = workouts.single;
    expect(run.startedAt.toLocal(), DateTime(2026, 12, 8, 7));
    expect(run.completedAt?.toLocal(), DateTime(2026, 12, 8, 7, 31));
    expect(run.exercises.single.sets.single.meters, 5200);
    expect(await log.refs(HealthRecordKind.workoutImported), {run.id});
    expect(store.workouts, isEmpty);
  });

  test('weigh-ins and body fat since that day go out once', () async {
    await weights.save(
      WeighIn(id: 'before', day: CalendarDay(2026, 12, 6), kilograms: 81),
    );
    await log.enable(DateTime(2026, 12, 7, 9));
    await weights.save(
      WeighIn(id: 'today', day: CalendarDay(2026, 12, 8), kilograms: 80.4),
    );
    await BodyMeasurementRepository(db).save(
      Measurement(
        id: 'bf',
        day: CalendarDay(2026, 12, 7),
        kind: MeasurementKind.bodyFat,
        value: 17.5,
      ),
    );
    await sync.run();
    await sync.run();
    expect(store.writtenWeights, [(now, 80.4)]);
    expect(store.writtenBodyFat, [(DateTime(2026, 12, 7, 12), 17.5)]);
  });

  test('the body comes in with the switch; none of it goes back', () async {
    await weights.save(
      WeighIn(id: 'mine', day: CalendarDay(2026, 12, 8), kilograms: 80),
    );
    store.body.addAll([
      HealthBodySample(
        sampleId: 's1',
        metric: HealthBodyMetric.weight,
        at: DateTime(2026, 12, 5, 7),
        value: 81.2,
      ),
      HealthBodySample(
        sampleId: 'own',
        metric: HealthBodyMetric.weight,
        at: DateTime(2026, 12, 4, 7),
        value: 82,
        fromThisApp: true,
      ),
    ]);
    await log.enable(DateTime(2026, 12, 1));
    await log.mark(HealthRecordKind.bodyReading, 'on', DateTime(2026, 12, 1));
    await sync.run();
    final kept = await HealthBodyRepository(db).all();
    expect(kept.map((s) => s.sampleId), ['s1']);
    // The typed weigh-ins stay as they were; only the own one goes out.
    expect((await weights.all()).map((w) => w.id), ['mine']);
    expect(store.writtenWeights.map((w) => w.$2), [80]);
  });

  test('a copy of the store\'s weight never goes back to it', () async {
    await log.enable(DateTime(2026, 12, 1));
    await weights.save(
      WeighIn(
        id: 'health:s9',
        day: CalendarDay(2026, 12, 8),
        kilograms: 79.5,
        source: WeighInSource.health,
      ),
    );
    await sync.run();
    expect(store.writtenWeights, isEmpty);
  });

  test('readiness: resting heart rate and sleep by day', () async {
    await log.enable(DateTime(2026, 12, 1));
    store.restingRates.add(RestingHeartRate(DateTime(2026, 12, 8, 6), 52));
    store.sleepSpans.add(
      SleepSpan(DateTime(2026, 12, 7, 23), DateTime(2026, 12, 8, 7)),
    );
    final inputs = await sync.readiness();
    expect(inputs.restingHeartRate, {CalendarDay(2026, 12, 8): 52});
    expect(inputs.sleep, {CalendarDay(2026, 12, 8): const Duration(hours: 8)});
  });

  test('no store, nothing written', () async {
    store.state = HealthAvailability.unavailable;
    await log.enable(DateTime(2026, 12, 1));
    await finished('w1', DateTime(2026, 12, 8), 'squat');
    await sync.run();
    expect(store.workouts, isEmpty);
  });

  group('connected read-only, in Wellness focus (APP_FOCUS.md decision 7)', () {
    setUp(() async {
      await log.enable(DateTime(2026, 12, 7, 9));
      await log.mark(HealthRecordKind.readOnly, 'on', DateTime(2026, 12, 7, 9));
    });

    test('nothing to write: no write access is asked for', () async {
      await sync.run();
      expect(store.writeAccessAsks, 0);
      expect(await log.since(HealthRecordKind.readOnly), isNotNull);
    });

    test('a run of the watch comes in without asking to write', () async {
      store.storedWorkouts.add(
        HealthWorkoutSample(
          sampleId: 'hk-1',
          type: HealthWorkoutType.running,
          start: DateTime(2026, 12, 8, 7),
          end: DateTime(2026, 12, 8, 7, 31),
          meters: 5200,
          fromThisApp: false,
        ),
      );
      await sync.run();
      expect(await HistoryRepository(db).workouts(), hasLength(1));
      expect(store.writeAccessAsks, 0);
      expect(store.workouts, isEmpty);
    });

    test('the first workout logged by hand asks to write, once, and goes '
        'out', () async {
      await finished('w1', DateTime(2026, 12, 8), 'squat');
      await sync.run();
      expect(store.writeAccessAsks, 1);
      expect(store.workouts.map((w) => w.id), ['w1']);
      expect(await log.since(HealthRecordKind.readOnly), isNull);

      await finished('w2', DateTime(2026, 12, 8), 'run');
      await sync.run();
      expect(store.writeAccessAsks, 1);
      expect(store.workouts.map((w) => w.id), ['w1', 'w2']);
    });

    test('a weigh-in asks too; refused, it is asked no more', () async {
      store.grant = false;
      await weights.save(
        WeighIn(id: 'today', day: CalendarDay(2026, 12, 8), kilograms: 80.4),
      );
      await sync.run();
      await sync.run();
      expect(store.writeAccessAsks, 1);
    });
  });
}
