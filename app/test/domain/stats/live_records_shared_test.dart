import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/live_records.dart';

/// The cases the web marks the records of a running workout by
/// (`fixtures/live-records.json`): the app is the reference.
final _cases =
    (jsonDecode(File('../fixtures/live-records.json').readAsStringSync())
            as Map<String, Object?>)['cases']!
        as List;

final _start = DateTime.utc(2026, 12, 1, 9);

LoggedSet _set(Map<String, Object?> json) => LoggedSet(
  type: SetType.values.byName(json['type']! as String),
  index: json['index']! as int,
  loggedAt: _start.add(Duration(minutes: json['minute']! as int)),
  weight: json['weight'] as num?,
  reps: json['reps'] as int?,
);

void main() {
  for (final testCase in _cases.cast<Map<String, Object?>>()) {
    test(testCase['name']! as String, () {
      final workout = Workout(
        id: 'w',
        startedAt: _start,
        exercises: [
          for (final exercise
              in (testCase['exercises']! as List).cast<Map<String, Object?>>())
            WorkoutExercise(
              exerciseId: exercise['exercise']! as String,
              slotId: exercise['slot'] as String?,
              sets: [
                for (final set
                    in (exercise['sets']! as List).cast<Map<String, Object?>>())
                  _set(set),
              ],
            ),
        ],
      );
      final best = (testCase['best']! as Map).cast<String, num>();
      expect(
        liveRecords(workout, best).keys.toList()..sort(),
        testCase['expected'],
      );
    });
  }
}
