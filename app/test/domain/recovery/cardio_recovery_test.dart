import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/recovery/recovery.dart';

import '../../support/workout_builders.dart';

final _monday = DateTime(2026, 11, 30);

void main() {
  test('a run tires the legs by its time, though its exercise names only '
      'cardio', () {
    final state = recoveryOf(
      [
        workoutOn(_monday, {
          'run': [cardioSet(1800, 5000), cardioSet(600, 2000)],
        }),
      ],
      exercises: const {
        'run': Exercise(
          id: 'run',
          name: 'Run',
          primaryMuscles: [Muscle.cardio],
          inputMode: SetInputMode.distance,
        ),
      },
      now: DateTime(2026, 11, 30, 12),
    );
    expect(state.freshnessOf(Muscle.quads), lessThan(0.85));
    expect(state.freshnessOf(Muscle.calves), lessThan(1));
    expect(state.freshnessOf(Muscle.chest), 1);
  });

  test('cardio that names its muscles tires them like other sets', () {
    final state = recoveryOf(
      [
        workoutOn(_monday, {
          'sled': [cardioSet(300, 200), cardioSet(300, 200)],
        }),
      ],
      exercises: const {
        'sled': Exercise(
          id: 'sled',
          name: 'Sled push',
          primaryMuscles: [Muscle.quads],
          inputMode: SetInputMode.distance,
        ),
      },
      now: DateTime(2026, 11, 30, 12),
    );
    expect(state.freshnessOf(Muscle.quads), lessThan(1));
    expect(state.freshnessOf(Muscle.chest), 1);
  });
}
