import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/distance_unit.dart';
import 'package:soretoday/domain/stats/training_sets.dart';

LoggedSet _set({
  SetType type = SetType.working,
  int? seconds,
  num? meters,
  num? weight,
  int? reps,
}) => LoggedSet(
  type: type,
  index: 0,
  loggedAt: DateTime.utc(2026, 12, 6),
  seconds: seconds,
  meters: meters,
  weight: weight,
  reps: reps,
);

void main() {
  test('pace and speed come from time and distance', () {
    expect(paceOf(1500, 5000, DistanceUnit.km), 300);
    expect(speedOf(1500, 5000, DistanceUnit.km), 12);
    expect(paceOf(600, 1609.344, DistanceUnit.mi), closeTo(600, 1e-9));
    expect(paceOf(null, 5000, DistanceUnit.km), isNull);
    expect(paceOf(1500, 0, DistanceUnit.km), isNull);
    expect(speedOf(0, 5000, DistanceUnit.km), isNull);
  });

  test('cardio totals add time and distance, warm-ups included', () {
    final totals = CardioTotals.of([
      _set(type: SetType.warmup, seconds: 300, meters: 800),
      _set(seconds: 1200, meters: 3200),
      _set(seconds: 60),
    ]);
    expect((totals.seconds, totals.meters), (1560, 4000));
    expect(totals.isEmpty, isFalse);
  });

  test('a workout sums only its cardio exercises', () {
    final workout = Workout(
      id: 'w',
      startedAt: DateTime.utc(2026, 12, 6),
      exercises: [
        WorkoutExercise(exerciseId: 'bench', sets: [_set(weight: 80, reps: 8)]),
        WorkoutExercise(exerciseId: 'plank', sets: [_set(seconds: 60)]),
        WorkoutExercise(exerciseId: 'bike', sets: [_set(seconds: 900)]),
        WorkoutExercise(
          exerciseId: 'run',
          sets: [_set(seconds: 1500, meters: 5000)],
        ),
      ],
    );
    final totals = CardioTotals.ofWorkout(workout, distanceIds: {'bike'});
    expect((totals.seconds, totals.meters), (2400, 5000));
    final strength = Workout(
      id: 's',
      startedAt: DateTime.utc(2026, 12, 6),
      exercises: [workout.exercises.first],
    );
    expect(CardioTotals.ofWorkout(strength).isEmpty, isTrue);
  });

  test('a cardio set is work, a bare hold is not', () {
    expect(isWorkSet(_set(meters: 400)), isTrue);
    expect(isWorkSet(_set(seconds: 600)), isTrue);
    expect(isWorkSet(_set(type: SetType.hold, seconds: 20)), isFalse);
    expect(isWorkSet(_set(type: SetType.warmup, seconds: 300)), isFalse);
    expect(setVolume(_set(seconds: 600, meters: 2000)), 0);
  });
}
