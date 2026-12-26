import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_plan.dart';
import 'package:soretoday/domain/cardio/guided_result.dart';
import 'package:soretoday/domain/cardio/guided_session.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';

final _at = DateTime(2026, 12, 10, 18);

LoggedSet _set(SetType type, int index, int seconds, List<int>? zones) =>
    LoggedSet(
      type: type,
      index: index,
      loggedAt: _at,
      seconds: seconds,
      cardio: zones == null ? null : CardioMetrics(zoneSeconds: zones),
    );

void main() {
  final plan = cardioRoutine(
    buildGuidedSession(
      GuidedIntent.fatBurn,
      CardioModality.outdoorRun,
      minutes: 15,
    ),
    id: 'g1',
    name: 'Fat burn',
    exerciseId: 'run',
  );
  Workout workout(List<LoggedSet> sets) => Workout(
    id: 'w1',
    startedAt: _at,
    plan: plan,
    exercises: [
      WorkoutExercise(exerciseId: 'run', slotId: 'g1-cardio', sets: sets),
    ],
  );

  test('counts the main part only: 9 of 10 minutes in zone 2', () {
    final result = guidedResultOf(
      workout([
        _set(SetType.warmup, 0, 180, [180, 0, 0, 0, 0]),
        _set(SetType.working, 0, 600, [0, 540, 60, 0, 0]),
        _set(SetType.working, 1, 120, [120, 0, 0, 0, 0]),
      ]),
    );
    expect(result?.intent, GuidedIntent.fatBurn);
    expect(result?.range, (inRange: 540, measured: 600));
  });

  test('no heart rate, no result; a plain workout has none', () {
    expect(
      guidedResultOf(workout([_set(SetType.working, 0, 600, null)])),
      isNull,
    );
    expect(guidedResultOf(Workout(id: 'w2', startedAt: _at)), isNull);
  });
}
