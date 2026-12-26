import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/muscle_volume.dart';
import 'package:soretoday/domain/stats/training_sets.dart';
import 'package:soretoday/domain/stats/volume_period.dart';

/// The cases the API's weekly volume test reads too
/// (`fixtures/weekly-muscle-volume.json`): the app is the reference, and
/// the API must give the same numbers.
final _shared = jsonDecode(
  File('../fixtures/weekly-muscle-volume.json').readAsStringSync(),
) as Map<String, Object?>;

Map<String, Exercise> _exercises() => {
  for (final MapEntry(:key, :value)
      in (_shared['exercises']! as Map<String, Object?>).entries)
    key: Exercise(
      id: key,
      name: key,
      primaryMuscles: _strings((value! as Map)['primaryMuscles']),
      secondaryMuscles: _strings((value as Map)['secondaryMuscles']),
    ),
};

List<String> _strings(Object? list) => [
  for (final item in list! as List) item as String,
];

LoggedSet _set(Map<String, Object?> json, int index, DateTime at) => LoggedSet(
  type: SetType.values.byName(json['type']! as String),
  index: index,
  loggedAt: at,
  weight: json['weight'] as num?,
  weightText: json['weightText'] as String?,
  reps: json['reps'] as int?,
  seconds: json['seconds'] as int?,
  meters: json['meters'] as num?,
);

Workout _workout(Map<String, Object?> json, int number) {
  final startedAt = DateTime.parse(json['startedAt']! as String);
  return Workout(
    id: 'w$number',
    startedAt: startedAt,
    exercises: [
      for (final exercise in json['exercises']! as List)
        WorkoutExercise(
          exerciseId: (exercise as Map)['exerciseId'] as String,
          sets: [
            for (final (index, set) in (exercise['sets'] as List).indexed)
              _set((set as Map).cast(), index, startedAt),
          ],
        ),
    ],
  );
}

void main() {
  final exercises = _exercises();

  for (final testCase in _shared['cases']! as List) {
    final json = testCase as Map<String, Object?>;
    test(json['name']! as String, () {
      final workouts = [
        for (final (i, w) in (json['workouts']! as List).indexed)
          _workout((w as Map).cast(), i),
      ];
      final index = VolumeIndex.of(workouts);
      for (final week in json['weeks']! as List) {
        final expected = (week as Map).cast<String, Object?>();
        final start = DateTime.parse(expected['weekStart']! as String);
        final period = VolumePeriod(start, start.add(const Duration(days: 7)));
        final volume = muscleVolumeOf(index, exercises, period);
        final workSets = workouts
            .where(
              (w) =>
                  !w.startedAt.isBefore(period.from) &&
                  w.startedAt.isBefore(period.to),
            )
            .fold(0, (sum, w) => sum + WorkoutTotals.of(w).sets);
        expect(volume.sets, {
          for (final MapEntry(:key, :value)
              in (expected['muscles']! as Map).entries)
            key as String: (value as num).toDouble(),
        }, reason: expected['weekStart'] as String);
        expect(workSets, expected['workSets']);
      }
    });
  }
}
