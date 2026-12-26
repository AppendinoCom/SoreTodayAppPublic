import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/exercise_sessions.dart';

Workout _workout(
  String id,
  int day, {
  String? name,
  String exercise = 'press',
}) => Workout(
  id: id,
  startedAt: DateTime.utc(2026, 11, day, 9),
  name: name,
  exercises: [
    WorkoutExercise(
      exerciseId: exercise,
      sets: [
        LoggedSet(
          type: SetType.working,
          index: 0,
          weight: 80,
          reps: 8,
          loggedAt: DateTime.utc(2026, 11, day, 9),
        ),
      ],
    ),
  ],
);

void main() {
  test('earlier workouts newest first, without the one in progress', () {
    final sessions = pastSessionsOf('press', [
      _workout('a', 1),
      _workout('now', 10),
      _workout('b', 5, name: 'Push'),
      _workout('c', 3, exercise: 'curl'),
    ], currentWorkoutId: 'now');
    expect([for (final s in sessions) s.workoutId], ['b', 'a']);
    expect(sessions.first.name, 'Push');
  });

  test('an exercise never done has no history', () {
    expect(
      pastSessionsOf('squat', [_workout('a', 1)], currentWorkoutId: 'x'),
      isEmpty,
    );
  });
}
