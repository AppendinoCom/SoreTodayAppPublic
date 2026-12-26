import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';

import '../cardio/shared_cases.dart';

/// The exercises and workouts of the shared cases of the statistics
/// (`strength-progress`, `muscle-recovery`, `activity-year`).
Map<String, Exercise> exercisesOf(Json file) => {
  for (final MapEntry(key: id, :value) in (file['exercises']! as Json).entries)
    id: _exercise(id, value! as Json),
};

Exercise _exercise(String id, Json json) => Exercise(
  id: id,
  name: json['name'] as String? ?? id,
  primaryMuscles: _strings(json['primaryMuscles']),
  secondaryMuscles: _strings(json['secondaryMuscles']),
  inputMode: json['inputMode'] == null
      ? null
      : SetInputMode.fromJson(json['inputMode'] as String?),
);

List<String> _strings(Object? list) => (list! as List<Object?>).cast();

List<Workout> workoutsOf(Json shared) => [
  for (final json in casesOf(shared, 'workouts'))
    Workout(
      id: json['id']! as String,
      startedAt: DateTime.parse(json['startedAt']! as String),
      completedAt: switch (json['completedAt']) {
        final String at => DateTime.parse(at),
        _ => null,
      },
      position: json['week'] == null
          ? null
          : ProgramPosition(
              programId: 'p',
              cycle: 1,
              weekNumber: json['week']! as int,
              dayId: 'd',
            ),
      exercises: [
        for (final exercise in casesOf(json, 'exercises'))
          WorkoutExercise(
            exerciseId: exercise['exerciseId']! as String,
            sets: [
              for (final set in casesOf(exercise, 'sets'))
                for (var i = 0; i < (set['times'] as int? ?? 1); i++)
                  _set(set, i, DateTime.parse(json['startedAt']! as String)),
            ],
          ),
      ],
    ),
];

LoggedSet _set(Json json, int index, DateTime at) => LoggedSet(
  type: SetType.values.byName(json['type']! as String),
  index: index,
  loggedAt: at,
  weight: json['weight'] as num?,
  reps: json['reps'] as int?,
  seconds: json['seconds'] as int?,
  meters: json['meters'] as num?,
  rir: json['rir'] as num?,
  cardio: CardioMetrics.fromJson(json['cardio']),
);
