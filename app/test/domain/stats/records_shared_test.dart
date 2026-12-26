import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/records.dart';

/// The cases the API's coach overview reads too
/// (`fixtures/records-by-workout.json`): the app is the reference.
final _cases =
    (jsonDecode(File('../fixtures/records-by-workout.json').readAsStringSync())
            as Map<String, Object?>)['cases']!
        as List;

LoggedSet _set(Map<String, Object?> json, int index, DateTime at) => LoggedSet(
  type: SetType.values.byName(json['type']! as String),
  index: index,
  loggedAt: at.add(Duration(minutes: index + 1)),
  weight: json['weight'] as num?,
  reps: json['reps'] as int?,
  seconds: json['seconds'] as int?,
  meters: json['meters'] as num?,
);

Workout _workout(Map<String, Object?> json) {
  final at = DateTime.parse(json['startedAt']! as String);
  return Workout(
    id: json['id']! as String,
    startedAt: at,
    exercises: [
      for (final exercise
          in (json['exercises']! as List).cast<Map<String, Object?>>())
        WorkoutExercise(
          exerciseId: exercise['exerciseId']! as String,
          sets: [
            for (final (index, set)
                in (exercise['sets']! as List)
                    .cast<Map<String, Object?>>()
                    .indexed)
              _set(set.cast<String, Object?>(), index, at),
          ],
        ),
    ],
  );
}

void main() {
  for (final testCase in _cases) {
    final json = (testCase as Map).cast<String, Object?>();
    test(json['name']! as String, () {
      final workouts = [
        for (final w
            in (json['workouts']! as List).cast<Map<String, Object?>>())
          _workout(w.cast<String, Object?>()),
      ];
      final found = recordsByWorkout(workouts);
      final shown = {
        for (final MapEntry(key: workoutId, value: exercises) in found.entries)
          workoutId: {
            for (final MapEntry(key: id, value: kinds) in exercises.entries)
              id: [for (final kind in kinds) kind.name]..sort(),
          },
      };
      expect(shown, json['expected']);
    });
  }
}
