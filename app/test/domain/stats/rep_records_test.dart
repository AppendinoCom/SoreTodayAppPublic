import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/exercise_sessions.dart';
import 'package:soretoday/domain/stats/rep_records.dart';

ExerciseSession _session(String id, int day, List<(num?, int?)> sets) {
  final at = DateTime.utc(2026, 12, day);
  return ExerciseSession(
    workoutId: id,
    at: at,
    sets: [
      for (final (i, (weight, reps)) in sets.indexed)
        LoggedSet(
          type: SetType.working,
          index: i,
          loggedAt: at,
          weight: weight,
          reps: reps,
        ),
    ],
  );
}

void main() {
  test('a set is a best for its reps and every lower count', () {
    final records = repRecordsOf([
      _session('a', 1, [(100, 5), (90, 8)]),
      _session('b', 2, [(105, 2), (100, 5)]),
    ]);
    expect(
      [for (final r in records) (r.reps, r.weight, r.workoutId, r.setReps)],
      [
        (1, 105, 'b', 2),
        (2, 105, 'b', 2),
        (3, 100, 'a', 5),
        (4, 100, 'a', 5),
        (5, 100, 'a', 5),
        (6, 90, 'a', 8),
        (7, 90, 'a', 8),
        (8, 90, 'a', 8),
      ],
    );
  });

  test('sets without weight or reps, and warm-ups, hold nothing', () {
    final warmup = ExerciseSession(
      workoutId: 'w',
      at: DateTime.utc(2026, 12, 3),
      sets: [
        LoggedSet(
          type: SetType.warmup,
          index: 0,
          loggedAt: DateTime.utc(2026, 12, 3),
          weight: 200,
          reps: 3,
        ),
      ],
    );
    expect(
      repRecordsOf([
        _session('a', 1, [(null, 10), (0, 10), (50, null)]),
        warmup,
      ]),
      isEmpty,
    );
  });

  test('counts above the cap are left out', () {
    final records = repRecordsOf([
      _session('a', 1, [(40, 20)]),
    ], maxReps: 3);
    expect([for (final r in records) r.reps], [1, 2, 3]);
  });
}
