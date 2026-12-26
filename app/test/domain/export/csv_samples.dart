import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/workout.dart';

/// A history with every kind of set the CSV export writes: weights, a
/// band, holds, a drop set, effort, a run with its watch data, a note
/// with a comma, quotes and a line break, a program day and an empty
/// workout.
final csvStart = DateTime(2026, 3, 7, 18, 20, 5);

LoggedSet csvSet(
  SetType type,
  int index, {
  num? weight,
  String? weightText,
  int? reps,
  int? seconds,
  num? meters,
  num? rir,
  int? rest,
  CardioMetrics? cardio,
}) => LoggedSet(
  type: type,
  index: index,
  loggedAt: csvStart,
  weight: weight,
  weightText: weightText,
  reps: reps,
  seconds: seconds,
  meters: meters,
  rir: rir,
  restSecondsActual: rest,
  cardio: cardio,
);

final csvBench = WorkoutExercise(
  exerciseId: 'own.bench',
  sets: [
    csvSet(SetType.warmup, 0, weight: 40, reps: 10),
    csvSet(SetType.working, 0, weight: 82.5, reps: 8, rir: 2, rest: 150),
    csvSet(SetType.working, 1, weight: 82.5, reps: 7, rir: 0),
    csvSet(SetType.drop, 0, weight: 60, reps: 10),
    csvSet(SetType.myoRep, 0, weight: 60, reps: 4),
  ],
);

final csvBand = WorkoutExercise(
  exerciseId: 'own.pullapart',
  sets: [
    csvSet(SetType.working, 0, weightText: 'Red band', reps: 15),
    csvSet(SetType.hold, 0, seconds: 30),
    csvSet(SetType.partial, 0, weightText: 'Red band', reps: 6, rir: 1.5),
    csvSet(SetType.extension, 0, reps: 3),
  ],
);

final csvRun = WorkoutExercise(
  exerciseId: 'own.run',
  sets: [
    csvSet(
      SetType.working,
      0,
      seconds: 1500,
      meters: 5000,
      cardio: const CardioMetrics(
        incline: 1.5,
        heartRate: 152,
        cadence: 170,
        calories: 380,
        elevation: 42,
        effort: 7,
      ),
    ),
  ],
);

final csvSwim = WorkoutExercise(
  exerciseId: 'own.swim',
  sets: [
    csvSet(
      SetType.working,
      0,
      seconds: 900,
      meters: 750,
      cardio: const CardioMetrics(
        poolLength: 25,
        laps: 30,
        stroke: SwimStroke.freestyle,
        level: 3,
      ),
    ),
  ],
);

final csvNames = {
  'own.bench': 'Bench Press, "paused"',
  'own.pullapart': 'Band Pull-Apart',
  'own.run': 'Run',
  'own.swim': 'Swim',
};

final csvProgram = Program(
  id: 'prog',
  name: 'Upper/Lower',
  days: const [Routine(id: 'day1', name: 'Upper A')],
  weeks: const [ProgramWeek(), ProgramWeek()],
);

/// Three workouts with sets, oldest first, and one without any.
final csvWorkouts = [
  Workout(
    id: 'w1',
    startedAt: csvStart,
    completedAt: csvStart.add(const Duration(minutes: 65)),
    position: const ProgramPosition(
      programId: 'prog',
      cycle: 1,
      weekNumber: 2,
      dayId: 'day1',
    ),
    exercises: [csvBench, csvBand],
  ),
  Workout(
    id: 'w2',
    startedAt: csvStart.add(const Duration(days: 1)),
    completedAt: csvStart.add(const Duration(days: 1, minutes: 40)),
    name: 'Cardio',
    exercises: [csvRun, csvSwim],
  ),
  Workout(
    id: 'empty',
    startedAt: csvStart.add(const Duration(days: 2)),
    name: 'Nothing logged',
    exercises: const [
      WorkoutExercise(exerciseId: 'own.bench', isSkipped: true),
    ],
  ),
];

final csvNotes = [
  ExerciseNote(
    exerciseId: 'own.bench',
    text: 'Elbows in, "slow" down\nnext time: 85',
    createdAt: csvStart.add(const Duration(minutes: 10)),
  ),
  // Written on another day: not a note of the workout.
  ExerciseNote(
    exerciseId: 'own.bench',
    text: 'Old note',
    createdAt: csvStart.subtract(const Duration(days: 3)),
  ),
];
