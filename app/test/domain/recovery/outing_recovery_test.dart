import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/cardio/cardio_muscles.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/recovery/recovery.dart';

import '../../support/workout_builders.dart';

final _monday = DateTime(2026, 11, 30);
final _noon = DateTime(2026, 11, 30, 14);

Exercise _library(String id, String name) => Exercise(
  id: id,
  name: name,
  primaryMuscles: const [Muscle.cardio],
  libraryId: id,
  inputMode: SetInputMode.distance,
);

final _exercises = {
  'cardio-swim': _library('cardio-swim', 'Swimming'),
  'cardio-hike': _library('cardio-hike', 'Hiking'),
  'cardio-cycle': _library('cardio-cycle', 'Cycling'),
  'cardio-other': _library('cardio-other', 'Other Activity'),
};

RecoveryState _after(String id, List<LoggedSet> sets) => recoveryOf(
  [
    workoutOn(_monday, {id: sets}),
  ],
  exercises: _exercises,
  now: _noon,
);

LoggedSet _timed(int seconds, {int? effort}) => LoggedSet(
  type: SetType.working,
  index: 0,
  loggedAt: _monday,
  seconds: seconds,
  meters: 0,
  cardio: effort == null ? null : CardioMetrics(effort: effort),
);

void main() {
  test('an hour of swimming tires the lats and shoulders, not the legs', () {
    final state = _after('cardio-swim', [cardioSet(3600, 2400)]);
    expect(state.freshnessOf(Muscle.lats), lessThan(0.6));
    expect(state.freshnessOf(Muscle.frontDelts), lessThan(1));
    expect(state.freshnessOf(Muscle.abs), lessThan(1));
    expect(state.freshnessOf(Muscle.quads), greaterThan(0.9));
  });

  test('a hike and a ride tire the legs, the hike more', () {
    final hike = _after('cardio-hike', [cardioSet(7200, 14000)]);
    final ride = _after('cardio-cycle', [cardioSet(7200, 50000)]);
    expect(hike.freshnessOf(Muscle.quads), lessThan(1));
    expect(ride.freshnessOf(Muscle.quads), lessThan(1));
    expect(
      hike.freshnessOf(Muscle.glutes),
      lessThan(ride.freshnessOf(Muscle.glutes)),
    );
    expect(hike.freshnessOf(Muscle.lats), 1);
  });

  test('a swim of many short repeats counts by its time, not its sets', () {
    final repeats = _after('cardio-swim', [
      for (var i = 0; i < 16; i++) cardioSet(100, 100),
    ]);
    final steady = _after('cardio-swim', [cardioSet(1600, 1600)]);
    expect(
      repeats.freshnessOf(Muscle.lats),
      closeTo(steady.freshnessOf(Muscle.lats), 0.001),
    );
  });

  test('an easy outing tires less than a hard one; a long one has a '
      'ceiling', () {
    final easy = _after('cardio-hike', [_timed(3600, effort: 3)]);
    final hard = _after('cardio-hike', [_timed(3600, effort: 8)]);
    expect(
      easy.freshnessOf(Muscle.quads),
      greaterThan(hard.freshnessOf(Muscle.quads)),
    );
    // Six hard sets on the quads at most, however long it went on.
    final day = _after('cardio-hike', [_timed(8 * 3600, effort: 8)]);
    final twoDays = _after('cardio-hike', [_timed(16 * 3600, effort: 8)]);
    expect(
      day.freshnessOf(Muscle.quads),
      closeTo(twoDays.freshnessOf(Muscle.quads), 0.001),
    );
  });

  test('another activity tires the legs a little, never the arms', () {
    final state = _after('cardio-other', [_timed(3600)]);
    expect(state.freshnessOf(Muscle.quads), lessThan(1));
    expect(state.freshnessOf(Muscle.biceps), 1);
    expect(cardioMuscleProfile(CardioModality.other), isNotEmpty);
  });
}
