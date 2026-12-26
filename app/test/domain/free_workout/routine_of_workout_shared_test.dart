import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/free_workout/free_plan.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/workout.dart';

/// The cases the API makes a routine of a workout by
/// (`fixtures/routine-of-workout.json`): the app is the reference.
final _cases =
    (jsonDecode(File('../fixtures/routine-of-workout.json').readAsStringSync())
            as Map<String, Object?>)['cases']!
        as List;

final _at = DateTime.utc(2026, 12);

Routine? _routine(Object? json) =>
    json == null ? null : Routine.fromJson((json as Map).cast());

WorkoutExercise _exercise(Map<String, Object?> json) => WorkoutExercise(
  exerciseId: json['exercise']! as String,
  slotId: json['slot'] as String?,
  sets: [
    for (final (index, set)
        in (json['sets']! as List).cast<Map<String, Object?>>().indexed)
      LoggedSet(
        type: SetType.values.byName(set['type']! as String),
        index: index,
        loggedAt: _at,
        weight: set['weight'] as num?,
        weightText: set['weightText'] as String?,
        reps: set['reps'] as int?,
        meters: set['meters'] as num?,
      ),
  ],
);

String? _offer(Routine? stored, Routine done) {
  if (done.slots.isEmpty) return null;
  if (stored == null) return 'save';
  return hasOtherShape(stored, done) ? 'update' : null;
}

void main() {
  for (final testCase in _cases.cast<Map<String, Object?>>()) {
    test(testCase['name']! as String, () {
      var added = 0;
      final done = routineOfWorkout(
        Workout(
          id: 'w',
          startedAt: _at,
          plan: _routine(testCase['plan']),
          exercises: [
            for (final exercise
                in (testCase['exercises']! as List)
                    .cast<Map<String, Object?>>())
              _exercise(exercise),
          ],
        ),
        id: 'new',
        name: ' Mine ',
        newSlotId: () => 'n${added++}',
      );
      expect({
        'routine': jsonDecode(jsonEncode(done.toJson())),
        'offer': _offer(_routine(testCase['stored']), done),
      }, testCase['expected']);
    });
  }
}
