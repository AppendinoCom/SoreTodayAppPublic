import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/training_sets.dart';

/// The cases the API's workout totals read too
/// (`fixtures/workout-duration.json`): the app is the reference.
final _cases =
    (jsonDecode(File('../fixtures/workout-duration.json').readAsStringSync())
            as Map<String, Object?>)['cases']!
        as List;

DateTime? _at(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

Workout _workout(Map<String, Object?> json) => Workout(
  id: 'w',
  startedAt: _at(json['startedAt'])!,
  completedAt: _at(json['completedAt']),
  pausedSeconds: json['pausedSeconds']! as int,
  pausedAt: _at(json['pausedAt']),
  exercises: [
    WorkoutExercise(
      exerciseId: 'e',
      sets: [
        for (final (index, at) in (json['setsLoggedAt']! as List).indexed)
          LoggedSet(
            type: SetType.working,
            index: index,
            loggedAt: _at(at)!,
            reps: 5,
          ),
      ],
    ),
  ],
);

void main() {
  for (final testCase in _cases.cast<Map<String, Object?>>()) {
    test(testCase['name']! as String, () {
      expect(
        workoutDuration(_workout(testCase))?.inSeconds,
        testCase['durationSeconds'],
      );
    });
  }
}
