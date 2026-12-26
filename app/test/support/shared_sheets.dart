import 'dart:convert';
import 'dart:io';

import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/workout_sheet.dart';

/// Reading the shared cases of a workout in progress
/// (`fixtures/workout-sheet.json`, `fixtures/rest-after-set.json`).

Map<String, Object?> sharedFixture(String name) =>
    jsonDecode(File('../fixtures/$name.json').readAsStringSync())
        as Map<String, Object?>;

List<Map<String, Object?>> casesOf(
  Map<String, Object?> shared, [
  String key = 'cases',
]) => (shared[key]! as List<Object?>).cast<Map<String, Object?>>();

Routine sharedPlan(Map<String, Object?> shared) => Routine(
  id: 'plan',
  name: 'Plan',
  slots: [
    for (final slot in shared['plan']! as List<Object?>)
      Slot.fromJson(slot! as Map<String, Object?>),
  ],
);

final _at = DateTime.utc(2026, 12, 22, 9);

/// `working1` as a logged set.
LoggedSet loggedSetOf(String text) {
  final digits = RegExp(r'\d+$').firstMatch(text)!;
  return LoggedSet(
    type: SetType.values.byName(text.substring(0, digits.start)),
    index: int.parse(digits[0]!),
    loggedAt: _at,
    reps: 8,
  );
}

Map<SetType, T> _byType<T>(Object? json, T Function(Object? value) read) => {
  for (final MapEntry(:key, :value)
      in (json as Map<String, Object?>? ?? const {}).entries)
    SetType.values.byName(key): read(value),
};

Workout sharedWorkout(List<Object?> rows, {List<String>? order}) => Workout(
  id: 'w',
  startedAt: _at,
  exerciseOrder: order ?? const [],
  exercises: [
    for (final row in rows.cast<Map<String, Object?>>())
      WorkoutExercise(
        exerciseId: row['exercise']! as String,
        slotId: row['slot'] as String?,
        isSkipped: row['skipped'] == true,
        completedAt: row['completed'] == true ? _at : null,
        extraSets: _byType(row['extra'], (value) => value! as int),
        removedSets: _byType(
          row['removed'],
          (value) => (value! as List<Object?>).cast<int>(),
        ),
        sets: [
          for (final set in (row['sets']! as List<Object?>).cast<String>())
            loggedSetOf(set),
        ],
      ),
  ],
);

/// The sheets as the fixtures write them: key and `warmup0* +working3`.
List<List<String>> sheetTexts(List<ExerciseSheet> sheets) => [
  for (final sheet in sheets)
    [
      sheet.key,
      [
        for (final line in sheet.lines)
          '${line.isExtra ? '+' : ''}${line.type.name}${line.index}'
              '${line.isLogged ? '*' : ''}',
      ].join(' '),
    ],
];
