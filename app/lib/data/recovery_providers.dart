import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/generator/exercise_use.dart';
import '../domain/model/routine.dart';
import '../domain/recovery/recovery.dart';
import '../domain/wellness/workout_readiness.dart';
import 'history_providers.dart';
import 'providers.dart';
import 'routine_providers.dart';
import 'workout_starter.dart';

/// How fresh every muscle is right now, from the training log; everything
/// fresh while the log or the exercises still load.
final recoveryProvider = Provider<RecoveryState>((ref) {
  final now = ref.watch(clockProvider)();
  final log = ref.watch(trainingLogProvider).value;
  final exercises = ref.watch(exerciseCatalogueProvider).value;
  if (log == null || exercises == null) return RecoveryState.fresh(now);
  return recoveryOf(log, exercises: exercises, now: now);
});

/// How often and when the lifter trained each exercise, by its id.
final exerciseUseProvider = Provider<Map<String, ExerciseUse>>(
  (ref) => exerciseUse(ref.watch(trainingLogProvider).value ?? const []),
);

/// Starts a workout from a generated plan and gives back the workout's
/// id. [plan] is the routine to train, [name] what the workout is called,
/// [readiness] the mark it starts with (READINESS_PLAN.md §11.6), written
/// with the workout so nothing eases it a second time.
typedef StartGeneratedWorkout = Future<String> Function(
  Routine plan,
  String name, {
  WorkoutReadiness? readiness,
});

/// The way a generated workout is started: as a workout outside the
/// program with the generated plan as its own. A free workout left open
/// with nothing logged gives way to it; the Generate screen asks about one
/// with sets first (`makeWayForFreeWorkout`). `null` would have the
/// Generate screen show a note instead of its start button.
final startGeneratedWorkoutProvider = Provider<StartGeneratedWorkout?>((ref) {
  final starter = ref.watch(workoutStarterProvider);
  return (plan, name, {readiness}) async {
    final open = await readOpenFreeWorkout(ref.read);
    if (open != null && open.exercises.every((done) => done.sets.isEmpty)) {
      await ref.read(workoutRepositoryProvider).delete(open.id);
    }
    return starter.start(plan: plan, name: name, readiness: readiness);
  };
});
