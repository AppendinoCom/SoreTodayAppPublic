import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';

/// A work set of `weight × reps`, logged at a fixed moment.
LoggedSet loggedSet(
  num? weight,
  int? reps, {
  SetType type = SetType.working,
  int index = 0,
  num? rir,
  String? weightText,
  DateTime? at,
}) => LoggedSet(
  type: type,
  index: index,
  loggedAt: at ?? DateTime(2026, 1, 1, 12),
  weight: weight,
  weightText: weightText,
  reps: reps,
  rir: rir,
);

/// A workout started at noon of a local day, so that no time zone moves it
/// to another one. [exercises] maps an exercise id to its sets.
Workout workoutOn(
  DateTime day,
  Map<String, List<LoggedSet>> exercises, {
  String? id,
  Duration? lasted,
  ProgramPosition? position,
}) {
  final start = DateTime(day.year, day.month, day.day, 12);
  return Workout(
    id: id ?? 'w-${day.toIso8601String().substring(0, 10)}',
    startedAt: start,
    completedAt: lasted == null ? null : start.add(lasted),
    position: position,
    exercises: [
      for (final MapEntry(key: exerciseId, value: sets) in exercises.entries)
        WorkoutExercise(
          exerciseId: exerciseId,
          sets: [
            for (final (index, set) in sets.indexed)
              LoggedSet(
                type: set.type,
                index: set.type == SetType.working ? index : set.index,
                loggedAt: start.add(Duration(minutes: 5 * (index + 1))),
                weight: set.weight,
                weightText: set.weightText,
                reps: set.reps,
                seconds: set.seconds,
                meters: set.meters,
                rir: set.rir,
                cardio: set.cardio,
              ),
          ],
        ),
    ],
  );
}

/// A set of an exercise logged by distance: a time and, mostly, a distance.
LoggedSet cardioSet(
  int? seconds,
  num? meters, {
  SetType type = SetType.working,
}) => LoggedSet(
  type: type,
  index: 0,
  loggedAt: DateTime(2026, 1, 1, 12),
  seconds: seconds,
  meters: meters,
);
