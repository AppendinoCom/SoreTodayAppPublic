import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/recovery/recovery.dart';
import 'package:soretoday/domain/recovery/recovery_summary.dart';

import '../../support/workout_builders.dart';

const _exercises = {
  'bench': Exercise(
    id: 'bench',
    name: 'Bench Press',
    primaryMuscles: [Muscle.chest],
    secondaryMuscles: [Muscle.triceps],
  ),
  'squat': Exercise(id: 'squat', name: 'Squat', primaryMuscles: [Muscle.quads]),
};

void main() {
  final day = DateTime(2026, 11, 30);
  final evening = DateTime(2026, 11, 30, 18);

  RecoveryState after(Map<String, int> sets) => recoveryOf(
    [
      workoutOn(day, {
        for (final MapEntry(key: id, value: count) in sets.entries)
          id: [for (var i = 0; i < count; i++) loggedSet(60, 8)],
      }),
    ],
    exercises: _exercises,
    now: evening,
  );

  test('the most tired muscles come first, the ready ones not at all', () {
    final state = after({'bench': 6, 'squat': 8});
    final tired = tiredMuscles(state);
    expect(tired.map((m) => m.muscle), [
      Muscle.quads,
      Muscle.chest,
      Muscle.triceps,
    ]);
    expect(tiredMuscles(state, limit: 1).single.muscle, Muscle.quads);
    expect(tiredMuscles(RecoveryState.fresh(evening)), isEmpty);
  });

  test('a part of the body is ready when none of its muscles recovers', () {
    final state = after({'bench': 8});
    final ready = readyRegions(state);
    expect(ready, isNot(contains(MuscleRegion.chest)));
    // The triceps helped: the arms wait with it, fresh biceps or not.
    expect(ready, isNot(contains(MuscleRegion.arms)));
    expect(ready, containsAll([MuscleRegion.back, MuscleRegion.legs]));
    expect(readyRegions(RecoveryState.fresh(evening)), recoveryRegions);
  });

  test('every followed muscle belongs to one part of the body', () {
    final state = RecoveryState.fresh(evening);
    final listed = [
      for (final region in recoveryRegions)
        ...musclesOfRegion(state, region).map((m) => m.muscle),
    ];
    expect(listed.toSet(), hasLength(listed.length));
    expect(listed.toSet(), state.muscles.map((m) => m.muscle).toSet());
  });
}
