import '../model/workout.dart';
import '../stats/training_sets.dart';

/// How well the lifter knows an exercise.
class ExerciseUse {
  const ExerciseUse({required this.sessions, required this.lastAt});

  /// Workouts with at least one work set of it.
  final int sessions;
  final DateTime lastAt;
}

/// What the lifter has trained, by exercise id.
Map<String, ExerciseUse> exerciseUse(Iterable<Workout> workouts) {
  final use = <String, ExerciseUse>{};
  for (final workout in workouts) {
    final trained = {
      for (final exercise in workout.exercises)
        if (exercise.sets.any(isWorkSet)) exercise.exerciseId,
    };
    for (final id in trained) {
      final known = use[id];
      use[id] = ExerciseUse(
        sessions: (known?.sessions ?? 0) + 1,
        lastAt: known == null || workout.startedAt.isAfter(known.lastAt)
            ? workout.startedAt
            : known.lastAt,
      );
    }
  }
  return use;
}
