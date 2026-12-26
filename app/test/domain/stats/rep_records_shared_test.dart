import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/exercise_sessions.dart';
import 'package:soretoday/domain/stats/rep_records.dart';

/// The cases the API's exercise history reads too
/// (`fixtures/rep-records.json`): the app is the reference.
final _cases =
    (jsonDecode(File('../fixtures/rep-records.json').readAsStringSync())
            as Map<String, Object?>)['cases']!
        as List;

ExerciseSession _session(Map<String, Object?> json) {
  final at = DateTime.parse(json['startedAt']! as String);
  return ExerciseSession(
    workoutId: json['workoutId']! as String,
    at: at,
    sets: [
      for (final (index, set)
          in (json['sets']! as List).cast<Map<String, Object?>>().indexed)
        LoggedSet(
          type: SetType.values.byName(set['type']! as String),
          index: index,
          loggedAt: at,
          weight: set['weight'] as num?,
          reps: set['reps'] as int?,
        ),
    ],
  );
}

void main() {
  for (final testCase in _cases.cast<Map<String, Object?>>()) {
    test(testCase['name']! as String, () {
      final sessions = [
        for (final s in (testCase['sessions']! as List))
          _session(s as Map<String, Object?>),
      ];
      final found = repRecordsOf(
        sessions,
        maxReps: testCase['maxReps']! as int,
      );
      expect([
        for (final r in found)
          {
            'reps': r.reps,
            'weight': r.weight,
            'setReps': r.setReps,
            'workoutId': r.workoutId,
          },
      ], testCase['expected']);
    });
  }
}
