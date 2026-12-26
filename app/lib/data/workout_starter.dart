import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/routine.dart';
import '../domain/wellness/workout_readiness.dart';
import 'providers.dart';

/// Opens workouts that follow no program day.
class WorkoutStarter {
  WorkoutStarter(this._ref);

  final Ref _ref;

  /// Starts a free workout now and returns its id, to open with
  /// `workoutRoute(id)`. [plan] is copied into the workout as its own
  /// plan; without one the workout starts empty. [routineId] names the
  /// stored routine the plan was taken from, if any. The workout is called
  /// [name], or after its plan. [readiness] is its Readiness mark from the
  /// start, `null` for an ordinary workout.
  Future<String> start({
    Routine? plan,
    String? routineId,
    String? name,
    WorkoutReadiness? readiness,
  }) async {
    final label = (name ?? plan?.name)?.trim() ?? '';
    final workout = await _ref
        .read(workoutRepositoryProvider)
        .start(
          plan: plan,
          routineId: routineId,
          name: label.isEmpty ? null : label,
          readiness: readiness,
          at: _ref.read(clockProvider)(),
        );
    return workout.id;
  }
}

final workoutStarterProvider = Provider<WorkoutStarter>(WorkoutStarter.new);
