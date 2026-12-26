import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/health/health_store.dart';
import 'package:soretoday/domain/health/health_workout_import.dart';
import 'package:soretoday/domain/heart_rate/workout_heart_rate.dart';
import 'package:soretoday/domain/model/workout.dart';

HealthWorkoutSample sample(
  String id,
  DateTime start, {
  int minutes = 31,
  HealthWorkoutType type = HealthWorkoutType.running,
  int? meters = 5200,
  bool fromThisApp = false,
}) => HealthWorkoutSample(
  sampleId: id,
  type: type,
  start: start,
  end: start.add(Duration(minutes: minutes)),
  meters: meters,
  fromThisApp: fromThisApp,
);

void main() {
  final now = DateTime(2026, 12, 9, 19);
  final morning = DateTime(2026, 12, 9, 7);

  List<String> imported(
    List<HealthWorkoutSample> samples, {
    List<Workout> existing = const [],
    Set<String> seen = const {},
  }) => [
    for (final i in healthWorkoutsToImport(
      samples,
      existing: existing,
      seen: seen,
      now: now,
    ))
      i.sampleId,
  ];

  test('a run of the Workout app comes in as an outdoor run', () {
    final result = healthWorkoutsToImport(
      [sample('a', morning)],
      existing: const [],
      seen: const {},
      now: now,
    );
    final entry = result.single.entry;
    expect(entry.modality, CardioModality.outdoorRun);
    expect(entry.start, morning);
    expect(entry.seconds, 31 * 60);
    expect(entry.meters, 5200);
  });

  test('what this app or its watch wrote, or was seen, stays out', () {
    expect(
      imported(
        [
          sample('own', morning, fromThisApp: true),
          sample('old', morning.add(const Duration(hours: 2))),
        ],
        seen: {'old'},
      ),
      isEmpty,
    );
  });

  test('lifting and anything under five minutes stay out', () {
    expect(
      imported([
        sample('lift', morning, type: HealthWorkoutType.strength),
        sample('short', morning.add(const Duration(hours: 3)), minutes: 4),
      ]),
      isEmpty,
    );
  });

  test('the same session recorded by the app or the watch is not doubled', () {
    final app = Workout(
      id: 'w',
      startedAt: morning.add(const Duration(minutes: 2)),
      completedAt: morning.add(const Duration(minutes: 30)),
    );
    expect(imported([sample('a', morning)], existing: [app]), isEmpty);
    // A workout still open counts until now.
    final open = Workout(id: 'o', startedAt: morning);
    expect(imported([sample('a', morning)], existing: [open]), isEmpty);
  });

  test('two copies of one run keep the longer one', () {
    expect(
      imported([
        sample('strava', morning, minutes: 30),
        sample('watch', morning.subtract(const Duration(minutes: 1))),
      ]),
      ['watch'],
    );
  });

  test('a walk after the gym is its own session', () {
    final gym = Workout(
      id: 'g',
      startedAt: morning,
      completedAt: morning.add(const Duration(minutes: 60)),
    );
    expect(
      imported(
        [
          sample(
            'walk',
            morning.add(const Duration(minutes: 55)),
            type: HealthWorkoutType.walking,
          ),
        ],
        existing: [gym],
      ),
      ['walk'],
    );
  });

  test('every kind of the store has a modality, lifting none', () {
    for (final type in HealthWorkoutType.values) {
      expect(
        modalityOfHealthType(type) == null,
        type == HealthWorkoutType.strength,
        reason: type.name,
      );
    }
  });

  test('a run or ride the store marks indoor is a treadmill or a bike', () {
    expect(
      modalityOfHealthType(HealthWorkoutType.running, indoor: true),
      CardioModality.treadmill,
    );
    expect(
      modalityOfHealthType(HealthWorkoutType.cycling, indoor: true),
      CardioModality.bike,
    );
    expect(
      modalityOfHealthType(HealthWorkoutType.swimming, indoor: true),
      CardioModality.swim,
    );
  });

  test('an imported entry carries the heart rate and the climb', () {
    final entry = importedEntry(
      HealthWorkoutSample(
        sampleId: 'h',
        type: HealthWorkoutType.hiking,
        start: morning,
        end: morning.add(const Duration(hours: 3)),
        fromThisApp: false,
        climbMeters: 640,
      ),
      heartRate: const WorkoutHeartRate(
        average: 128,
        max: 151,
        zoneSeconds: [600, 9000, 1200, 0, 0],
      ),
    )!;
    expect(entry.modality, CardioModality.hike);
    expect(entry.metrics!.heartRate, 128);
    expect(entry.metrics!.maxHeartRate, 151);
    expect(entry.metrics!.zoneSeconds, [600, 9000, 1200, 0, 0]);
    expect(entry.metrics!.elevation, 640);
    expect(importedEntry(sample('a', morning))!.metrics, isNull);
  });

  test('a workout imported without zones is matched to its sample', () {
    final runSample = sample('a', morning);
    final imported = workoutOnAt('imp', morning);
    final own = workoutOnAt('own', morning);
    final pairs = heartRateBackfill(
      [runSample, sample('mine', morning, fromThisApp: true)],
      workouts: [imported, own],
      imported: {'imp'},
    );
    expect(pairs.single.workout.id, 'imp');
    expect(pairs.single.sample.sampleId, 'a');
    final withZones = withHeartRate(
      null,
      const WorkoutHeartRate(
        average: 150,
        max: 170,
        zoneSeconds: [0, 0, 1, 0, 0],
      ),
    );
    expect(withZones.zoneSeconds, [0, 0, 1, 0, 0]);
  });
}

Workout workoutOnAt(String id, DateTime start) => Workout(
  id: id,
  startedAt: start,
  completedAt: start.add(const Duration(minutes: 31)),
  exercises: const [WorkoutExercise(exerciseId: 'run')],
);
