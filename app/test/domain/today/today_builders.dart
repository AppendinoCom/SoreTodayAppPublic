import 'package:soretoday/domain/cardio/cardio_log.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';

/// The exercises of today's tests.
const exercises = {
  'squat': Exercise(
    id: 'squat',
    name: 'Back Squat',
    primaryMuscles: ['quads', 'glutes'],
  ),
  'bench': Exercise(
    id: 'bench',
    name: 'Bench Press',
    primaryMuscles: ['chest'],
  ),
  'run': Exercise(
    id: 'run',
    name: 'Outdoor Run',
    inputMode: SetInputMode.distance,
  ),
};

/// Three sets of squats started at [start], finished 50 minutes later.
Workout lifting(String id, DateTime start) => Workout(
  id: id,
  startedAt: start,
  completedAt: start.add(const Duration(minutes: 50)),
  exercises: [
    WorkoutExercise(
      exerciseId: 'squat',
      sets: [
        for (var i = 0; i < 3; i++)
          LoggedSet(
            type: SetType.working,
            index: i,
            loggedAt: start.add(Duration(minutes: 10 * (i + 1))),
            weight: 100,
            reps: 5,
          ),
      ],
    ),
  ],
);

/// A finished workout of one run, started at [start].
Workout cardioWorkout(
  String id,
  DateTime start, {
  int minutes = 31,
  String? importedFrom,
}) => Workout(
  id: id,
  startedAt: start,
  completedAt: start.add(Duration(minutes: minutes)),
  importedFrom: importedFrom,
  exercises: [
    WorkoutExercise(
      exerciseId: 'run',
      sets: [
        LoggedSet(
          type: SetType.working,
          index: 0,
          loggedAt: start.add(Duration(minutes: minutes)),
          seconds: minutes * 60,
          meters: 5200,
        ),
      ],
    ),
  ],
);

/// The run of workout [workoutId] as cardio: 5.2 km in 31 minutes, easy.
CardioActivity run(
  String workoutId,
  DateTime at, {
  int minutes = 31,
  num meters = 5200,
  bool hard = false,
  List<int>? zones,
  CardioModality modality = CardioModality.outdoorRun,
}) => CardioActivity(
  workoutId: workoutId,
  exerciseId: 'run',
  at: at,
  modality: modality,
  seconds: minutes * 60,
  meters: meters,
  isHard: hard,
  zoneSeconds: zones,
);
