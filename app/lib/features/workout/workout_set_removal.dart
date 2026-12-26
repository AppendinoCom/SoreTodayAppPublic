import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/workout_providers.dart';
import '../../domain/free_workout/free_plan.dart';
import '../../domain/model/routine.dart';
import '../../domain/model/slot.dart';
import '../../domain/workout_sheet.dart';
import '../../domain/workout_sheet/set_removal.dart';
import 'workout_view.dart';

/// How an exercise's sets of one kind stood before one was taken out:
/// enough to put it back.
class RemovedSet {
  const RemovedSet._(this.sheet, this.line, this.plan);

  final ExerciseSheet sheet;
  final SetLine line;

  /// The workout's own plan before the change; `null` in a program's.
  final Routine? plan;

  /// The set had been logged: taking it out threw values away.
  bool get wasLogged => line.isLogged;
}

/// Taking one set out of today's workout (a swipe on its row), and putting
/// it back.
///
/// The program, the routine and later workouts keep the set. In this
/// workout its logged values go, and it is no longer shown or asked for:
/// set numbers close up, and a progression reads it as not done (see
/// `WorkoutExercise.removedSets`). Added sets at the end of a kind are
/// dropped outright, as the minus button does; so are the sets of a free
/// workout's own plan.
mixin WorkoutSetRemoval on AsyncNotifier<WorkoutView> {
  String get workoutId;

  /// Runs a write after the ones before it and lays the workout out again.
  Future<void> write(Future<void> Function() change);

  /// Rewrites the plan of a free workout.
  Future<void> editPlan(Routine Function(Routine plan) change);

  Slot? _ownSlot(ExerciseSheet sheet) =>
      state.requireValue.workout.isFree ? sheet.slot : null;

  /// Takes [line] out of [sheet] for this workout. Returns what undoes it,
  /// or `null` when the set has to stay (see [canRemoveLine]).
  Future<RemovedSet?> removeSetFromWorkout(
    ExerciseSheet sheet,
    SetLine line,
  ) async {
    if (!canRemoveLine(sheet, line)) return null;
    final type = line.type;
    final own = _ownSlot(sheet);
    final base = plannedCountOf(sheet, type);
    final removal = removeSetAt(
      index: line.index,
      count: setPlacesOf(sheet, type),
      floor: own == null ? base : 0,
      removed: sheet.removedSets[type] ?? const [],
    );
    final plan = own == null ? null : freePlanOf(state.requireValue.workout);
    // A free workout's plan changes first, so that no set it still has
    // shows again in between.
    if (own != null && removal.dropped > 0) {
      await editPlan((current) {
        var next = current;
        for (var i = 0; i < removal.dropped; i++) {
          next = withoutLastSet(next, own.id, type);
        }
        return next;
      });
    }
    final sessions = ref.read(workoutSessionRepositoryProvider);
    await write(() async {
      if (line.isLogged) await _unlog(sheet, line);
      await sessions.setRemovedSets(
        workoutId,
        exerciseId: sheet.exerciseId,
        slotId: sheet.slotId,
        removedSets: {...sheet.removedSets, type: removal.removed},
      );
      if (own != null || removal.dropped == 0) return;
      final places = setPlacesOf(sheet, type) - removal.dropped;
      final stored = sheet.extraSets[type] ?? 0;
      await sessions.setExtraSets(
        workoutId,
        exerciseId: sheet.exerciseId,
        slotId: sheet.slotId,
        extraSets: {...sheet.extraSets, type: (places - base).clamp(0, stored)},
      );
    });
    return RemovedSet._(sheet, line, plan);
  }

  /// Puts back what [removeSetFromWorkout] took out, logged values
  /// included.
  Future<void> restoreSet(RemovedSet removed) async {
    final RemovedSet(:sheet, :line, :plan) = removed;
    if (plan != null) await editPlan((_) => plan);
    final sessions = ref.read(workoutSessionRepositoryProvider);
    await write(() async {
      await sessions.setExtraSets(
        workoutId,
        exerciseId: sheet.exerciseId,
        slotId: sheet.slotId,
        extraSets: sheet.extraSets,
      );
      await sessions.setRemovedSets(
        workoutId,
        exerciseId: sheet.exerciseId,
        slotId: sheet.slotId,
        removedSets: sheet.removedSets,
      );
      final logged = line.logged;
      if (logged == null) return;
      await ref
          .read(workoutRepositoryProvider)
          .logSet(
            workoutId,
            exerciseId: sheet.exerciseId,
            slotId: sheet.slotId,
            set: logged,
          );
    });
  }

  Future<void> _unlog(ExerciseSheet sheet, SetLine line) => ref
      .read(workoutRepositoryProvider)
      .removeSet(
        workoutId,
        exerciseId: sheet.exerciseId,
        slotId: sheet.slotId,
        type: line.type,
        index: line.index,
        keepExercise: true,
      );
}
