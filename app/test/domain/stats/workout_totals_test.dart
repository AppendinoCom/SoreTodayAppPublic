import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/training_sets.dart';

final _at = DateTime.utc(2026, 12, 1, 18);

LoggedSet _set(SetType type, int index, {int? reps = 8, num? weight}) =>
    LoggedSet(
      type: type,
      index: index,
      reps: reps,
      weight: weight,
      loggedAt: _at,
    );

void main() {
  test('warm-ups are counted apart from the work sets', () {
    final workout = Workout(
      id: 'w',
      startedAt: _at,
      exercises: [
        WorkoutExercise(
          exerciseId: 'press',
          sets: [
            _set(SetType.warmup, 0, weight: 40),
            _set(SetType.warmup, 1, reps: null),
          ],
        ),
      ],
    );
    final totals = WorkoutTotals.of(workout);
    expect(totals.sets, 0);
    expect(totals.volume, 0);
    // The empty warm-up row holds nothing done.
    expect(totals.warmupSets, 1);
    expect(totals.isWarmupOnly, isTrue);
  });

  test('a workout with work done is not warm-ups only', () {
    final workout = Workout(
      id: 'w',
      startedAt: _at,
      exercises: [
        WorkoutExercise(
          exerciseId: 'press',
          sets: [
            _set(SetType.warmup, 0, weight: 40),
            _set(SetType.working, 0, weight: 80),
          ],
        ),
      ],
    );
    expect(WorkoutTotals.of(workout).isWarmupOnly, isFalse);
    expect(
      WorkoutTotals.of(Workout(id: 'e', startedAt: _at)).isWarmupOnly,
      isFalse,
    );
  });
}
