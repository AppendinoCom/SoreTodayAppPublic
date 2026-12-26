import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/recovery/recovery.dart';
import 'package:soretoday/domain/wellness/soreness.dart';

import '../../support/workout_builders.dart';

const _exercises = {
  'row': Exercise(
    id: 'row',
    name: 'Row',
    primaryMuscles: [Muscle.lats, Muscle.midBack],
    secondaryMuscles: [Muscle.biceps],
  ),
  'squat': Exercise(id: 'squat', name: 'Squat', primaryMuscles: [Muscle.quads]),
  'curl': Exercise(id: 'curl', name: 'Curl', primaryMuscles: [Muscle.biceps]),
};

void main() {
  final monday = DateTime(2026, 12, 14);
  final now = DateTime(2026, 12, 16, 9);

  test('three muscles at most, the most tired first, and the workouts they '
      'come from', () {
    final log = [
      workoutOn(monday, {
        'row': List.generate(8, (_) => loggedSet(60, 8)),
        'squat': List.generate(2, (_) => loggedSet(100, 5)),
      }, id: 'a'),
      workoutOn(monday.add(const Duration(days: 1)), {
        'curl': List.generate(6, (_) => loggedSet(15, 10)),
      }, id: 'b'),
    ];
    final state = recoveryOf(log, exercises: _exercises, now: now);
    final soreness = sorenessOf(state, log)!;
    expect(soreness.muscles, hasLength(3));
    expect(
      soreness.muscles.map((m) => m.muscle),
      containsAll([Muscle.lats, Muscle.midBack, Muscle.biceps]),
    );
    for (var i = 1; i < soreness.muscles.length; i++) {
      expect(
        soreness.muscles[i].freshness,
        greaterThanOrEqualTo(soreness.muscles[i - 1].freshness),
      );
    }
    expect(soreness.workouts, 2);
  });

  test('all fresh: no soreness line', () {
    final state = recoveryOf(const [], exercises: _exercises, now: now);
    expect(sorenessOf(state, const []), isNull);
  });

  test('one workout behind it', () {
    final log = [
      workoutOn(monday.add(const Duration(days: 1)), {
        'squat': List.generate(8, (_) => loggedSet(100, 5)),
      }),
    ];
    final state = recoveryOf(log, exercises: _exercises, now: now);
    final soreness = sorenessOf(state, log)!;
    expect(soreness.muscles.first.muscle, Muscle.quads);
    expect(soreness.workouts, 1);
  });
}
