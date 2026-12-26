import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';

import 'workout_builders.dart';

/// The exercises of [insightWorkouts].
const insightExercises = [
  Exercise(
    id: 'press',
    name: 'Bench Press',
    primaryMuscles: [Muscle.chest],
    secondaryMuscles: [Muscle.triceps, Muscle.frontDelts],
  ),
  Exercise(
    id: 'row',
    name: 'Barbell Row',
    primaryMuscles: [Muscle.back],
    secondaryMuscles: [Muscle.biceps],
  ),
  Exercise(
    id: 'squat',
    name: 'Back Squat',
    primaryMuscles: [Muscle.quads],
    secondaryMuscles: [Muscle.glutes],
  ),
  Exercise(id: 'curl', name: 'Cable Curl', primaryMuscles: [Muscle.biceps]),
  Exercise(id: 'plank', name: 'Plank'),
];

/// A year and a half of training up to Friday 4 December 2026: three
/// workouts a week from June 2025, a summer break in August 2025, a week
/// off in April 2026, drop sets on Fridays, and a workout begun and left
/// empty on Sunday 22 November 2026.
List<Workout> insightWorkouts() {
  final workouts = <Workout>[];
  var day = DateTime(2025, 6, 2);
  final end = DateTime(2026, 12, 4);
  var n = 0;
  while (!day.isAfter(end)) {
    final isBreak =
        (day.year == 2025 && day.month == 8) ||
        (day.isAfter(DateTime(2026, 4, 5)) &&
            day.isBefore(DateTime(2026, 4, 13)));
    if (!isBreak && const [1, 3, 5].contains(day.weekday)) {
      workouts.add(_session(day, n++));
    }
    day = DateTime(day.year, day.month, day.day + 1);
  }
  workouts.add(
    Workout(id: 'left-empty', startedAt: DateTime(2026, 11, 22, 18)),
  );
  return workouts;
}

Workout _session(DateTime day, int n) {
  List<LoggedSet> sets(int count, num weight) => [
    loggedSet(weight * 0.5, 10, type: SetType.warmup),
    for (var i = 0; i < count; i++) loggedSet(weight, 8, index: i),
  ];
  final extra = n % 3;
  return workoutOn(
    day,
    switch (day.weekday) {
      DateTime.monday => {
        'press': sets(3 + extra, 80),
        'curl': sets(2, 15),
        'plank': [loggedSet(null, 60)],
      },
      DateTime.wednesday => {'squat': sets(4 + extra, 120), 'row': sets(3, 70)},
      _ => {
        'press': [...sets(2, 75), loggedSet(55, 10, type: SetType.drop)],
        'row': sets(2 + extra, 70),
        'squat': sets(2, 100),
      },
    },
    id: 'w${day.toIso8601String().substring(0, 10)}',
    lasted: const Duration(minutes: 55),
  );
}

/// Saves [insightExercises] and [insightWorkouts] to [db].
Future<void> seedInsightHistory(AppDatabase db) async {
  await ExerciseRepository(db).saveAll(insightExercises);
  await WorkoutRepository(db).saveAll(insightWorkouts());
}
