import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/recovery/muscle_load.dart';
import 'package:soretoday/domain/recovery/recovery.dart';

import '../../support/workout_builders.dart';

const _exercises = {
  'bench': Exercise(
    id: 'bench',
    name: 'Bench Press',
    primaryMuscles: [Muscle.chest],
    secondaryMuscles: [Muscle.triceps, Muscle.frontDelts],
  ),
  'squat': Exercise(
    id: 'squat',
    name: 'Squat',
    primaryMuscles: [Muscle.quads],
    secondaryMuscles: [Muscle.glutes],
  ),
  'row': Exercise(id: 'row', name: 'Row', primaryMuscles: [Muscle.back]),
  'curl': Exercise(id: 'curl', name: 'Curl', primaryMuscles: [Muscle.biceps]),
};

final _monday = DateTime(2026, 11, 30);

List<LoggedSet> _sets(int count, {num? rir}) => [
  for (var i = 0; i < count; i++) loggedSet(60, 8, rir: rir),
];

/// The state [after] the noon a workout of [day] started at.
RecoveryState _stateAfter(
  Duration after,
  List<Workout> workouts, {
  DateTime? day,
}) {
  final from = day ?? _monday;
  return recoveryOf(
    workouts,
    exercises: _exercises,
    now: DateTime(from.year, from.month, from.day, 12).add(after),
  );
}

void main() {
  test('without a log every muscle is fresh', () {
    final state = recoveryOf(const [], exercises: _exercises, now: _monday);
    expect(state.isAllFresh, isTrue);
    expect(state.muscles, hasLength(recoveryMuscles.length));
    expect(state.freshnessOf(Muscle.chest), 1);
    expect(state.of(Muscle.chest)!.lastTrainedAt, isNull);
    expect(RecoveryState.fresh(_monday).isAllFresh, isTrue);
  });

  test('hard sets tire the primary muscle fully, a secondary one partly', () {
    final state = _stateAfter(Duration.zero, [
      workoutOn(_monday, {'bench': _sets(4)}),
    ]);
    expect(state.freshnessOf(Muscle.chest), closeTo(0.5, 0.001));
    expect(
      state.freshnessOf(Muscle.triceps),
      closeTo(1 - 4 * secondaryShare / setsToExhaust, 0.001),
    );
    expect(state.freshnessOf(Muscle.quads), 1);
    expect(state.isAllFresh, isFalse);
  });

  test('eight hard sets use a muscle up, more cannot go below nothing', () {
    final state = _stateAfter(Duration.zero, [
      workoutOn(_monday, {'bench': _sets(12)}),
    ]);
    expect(state.freshnessOf(Muscle.chest), 0);
    expect(state.of(Muscle.chest)!.percent, 0);
  });

  test('a muscle recovers over days and is whole in the end', () {
    final workouts = [
      workoutOn(_monday, {'bench': _sets(8)}),
    ];
    final hours = recoveryHoursOf(Muscle.chest);
    final values = [
      for (final day in [0, 1, 2, 3, 4])
        _stateAfter(Duration(days: day), workouts).freshnessOf(Muscle.chest),
    ];
    expect(values[0], 0);
    expect(values[1], closeTo(24 / hours, 0.001));
    expect(values[2], closeTo(48 / hours, 0.001));
    expect(values[3], 1);
    expect(values[4], 1);
  });

  test('a big muscle takes longer than a small one', () {
    final state = _stateAfter(const Duration(days: 2), [
      workoutOn(_monday, {'squat': _sets(8), 'curl': _sets(8)}),
    ]);
    expect(state.freshnessOf(Muscle.biceps), 1);
    expect(state.freshnessOf(Muscle.quads), closeTo(0.5, 0.001));
  });

  test('it says when the muscle is ready again', () {
    final state = _stateAfter(const Duration(days: 1), [
      workoutOn(_monday, {'squat': _sets(8)}),
    ]);
    final quads = state.of(Muscle.quads)!;
    expect(quads.lastTrainedAt, DateTime(2026, 11, 30, 12));
    expect(quads.readyAt, DateTime(2026, 12, 4, 12));
    expect(state.of(Muscle.chest)!.readyAt, isNull);
  });

  test('two workouts add up, with the rest between them counted', () {
    final state = _stateAfter(Duration.zero, day: DateTime(2026, 12, 1), [
      workoutOn(_monday, {'bench': _sets(4)}),
      workoutOn(DateTime(2026, 12, 1), {'bench': _sets(4)}),
    ]);
    // Half used on Monday, a third of it back by Tuesday, half used again.
    expect(
      state.freshnessOf(Muscle.chest),
      closeTo(1 - (0.5 - 1 / 3 + 0.5), 0.001),
    );
  });

  test('a region name tires each muscle of the region', () {
    final state = _stateAfter(Duration.zero, [
      workoutOn(_monday, {'row': _sets(8)}),
    ]);
    expect(state.freshnessOf(Muscle.lats), lessThan(1));
    expect(state.freshnessOf(Muscle.midBack), lessThan(1));
    expect(state.freshnessOf(Muscle.back), lessThan(1));
    expect(state.freshnessOfRegion(MuscleRegion.back), lessThan(1));
    expect(state.freshnessOfRegion(MuscleRegion.legs), 1);
  });

  test('warm-ups do not count and easy sets count half', () {
    final state = _stateAfter(Duration.zero, [
      workoutOn(_monday, {
        'bench': [
          loggedSet(20, 10, type: SetType.warmup),
          ..._sets(2, rir: easySetRir),
        ],
      }),
    ]);
    expect(
      state.freshnessOf(Muscle.chest),
      closeTo(1 - 1 / setsToExhaust, 0.001),
    );
  });

  test('an exercise nobody knows and an old workout tire nothing', () {
    final state = _stateAfter(Duration.zero, day: DateTime(2026, 12, 1), [
      workoutOn(DateTime(2026, 11, 1), {'bench': _sets(8)}),
      workoutOn(DateTime(2026, 12, 1), {'ghost': _sets(8)}),
    ]);
    expect(state.isAllFresh, isTrue);
  });
}
