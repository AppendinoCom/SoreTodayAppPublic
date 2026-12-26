import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/account/plan_manager_providers.dart';
import '../../data/providers.dart';
import '../../data/routine_providers.dart';
import '../../data/workout_providers.dart';
import '../../domain/model/routine.dart';
import '../../domain/model/slot.dart';
import '../../domain/model/slot_change.dart';
import '../../domain/plan/edit/day_edit.dart';
import '../../domain/plan/edit/day_weeks.dart';
import '../../domain/plan/edit/slot_patch.dart';
import '../../domain/program_resolver.dart';
import '../../domain/workout_sheet.dart';
import 'workout_view.dart';

/// Where a change to an exercise's plan made during a workout can last
/// beyond the workout.
enum PlanEditReach {
  /// The stored routine a free workout started from.
  routine,

  /// The program day of the workout, from this day of the run on.
  program,
}

/// Changing how an exercise of a workout is done (its sets, set types,
/// effort and rest) while training it, for today or for good.
///
/// Sets already logged stay as they were: only what the plan asks of the
/// sets still to come changes.
mixin WorkoutSlotEdits on AsyncNotifier<WorkoutView> {
  String get workoutId;

  /// Runs a write after the ones before it and lays the workout out again.
  Future<void> write(Future<void> Function() change);

  /// Rewrites the plan of a free workout (see `WorkoutPlanActions`).
  Future<void> editPlan(Routine Function(Routine plan) change);

  /// The slot of [sheet] as planned, effort targets included, which an
  /// edit starts from; `null` for an exercise outside the plan.
  Slot? plannedSlotOf(ExerciseSheet sheet) => state.value?.plannedDay?.slots
      .firstWhereOrNull((slot) => slot.id == sheet.slot?.id);

  /// Where a change to [sheet] could also be kept: the routine a free
  /// workout started from, when it still has the exercise, or the program
  /// day. `null` when the change can only be for today.
  Future<PlanEditReach?> lastingReachOf(ExerciseSheet sheet) async {
    final view = state.value;
    final slot = plannedSlotOf(sheet);
    if (view == null || slot == null || view.isFinished) return null;
    // A coach who manages the plan keeps it: changes stay with today.
    if (ref.read(planManagerProvider).value != null) return null;
    if (!view.isFree) {
      final isInProgram =
          view.baseDay?.slots.any((base) => base.id == slot.id) ?? false;
      return isInProgram ? PlanEditReach.program : null;
    }
    final routineId = view.workout.routineId;
    if (routineId == null) return null;
    final stored = await ref.read(routineRepositoryProvider).find(routineId);
    final hasSlot = stored?.slots.any((own) => own.id == slot.id) ?? false;
    return hasSlot ? PlanEditReach.routine : null;
  }

  /// Makes [sheet] planned as [edited] in this workout and, [lasting],
  /// also where it came from (see [lastingReachOf]).
  Future<void> editSlot(
    ExerciseSheet sheet,
    Slot edited, {
    bool lasting = false,
  }) async {
    final view = state.value;
    final before = plannedSlotOf(sheet);
    if (view == null || before == null || view.isReadOnly) return;
    final patch = slotEditPatch(before, edited);
    if (patch.isEmpty) return;
    final reach = lasting ? await lastingReachOf(sheet) : null;
    if (view.isFree) {
      await editPlan(
        (plan) => updateSlot(plan, _patched(plan, before.id, patch)),
      );
      if (reach == PlanEditReach.routine) {
        await _patchRoutine(view.workout.routineId!, before.id, patch);
      }
      return;
    }
    final programSlot = reach == PlanEditReach.program
        ? await _patchProgram(view, before, edited)
        : null;
    await _patchToday(
      before.id,
      patch,
      edited: edited,
      programSlot: programSlot,
    );
  }

  Slot _patched(Routine plan, String slotId, Map<String, Object?> patch) {
    final slot = plan.slots.firstWhere((slot) => slot.id == slotId);
    return applySlotPatch(slot, patch);
  }

  Future<void> _patchRoutine(
    String routineId,
    String slotId,
    Map<String, Object?> patch,
  ) async {
    final routines = ref.read(routineRepositoryProvider);
    final stored = await routines.find(routineId);
    if (stored == null || !stored.slots.any((slot) => slot.id == slotId)) {
      return;
    }
    await routines.save(
      updateSlot(stored, _patched(stored, slotId, patch)),
      at: ref.read(clockProvider)(),
    );
  }

  /// Keeps the change from [before] to [edited] in the run from this
  /// workout's day on, laid over the lifter's earlier lasting change to
  /// the slot, which stays. Later weeks keep their own planned sets: the
  /// change to the sets goes in as edits each week applies to its own
  /// (see `applySetEdits`). Gives back the slot as the run now plans it
  /// for today.
  Future<Slot?> _patchProgram(
    WorkoutView view,
    Slot before,
    Slot edited,
  ) async {
    final position = view.workout.position!;
    final run = await ref.read(programRepositoryProvider).activeRun();
    if (run == null || run.program.id != position.programId) return null;
    final earlier = activeSlotChange(
      run.program,
      run.changes,
      slotId: before.id,
      cycle: position.cycle,
      weekNumber: position.weekNumber,
      dayId: position.dayId,
    );
    final change = SlotChange(
      slotId: before.id,
      cycle: position.cycle,
      weekNumber: position.weekNumber,
      dayId: position.dayId,
      patch: composeSlotPatches(
        earlier?.patch,
        lastingSlotPatch(before, edited),
      ),
      changedAt: ref.read(clockProvider)(),
    );
    await ref
        .read(slotChangeRepositoryProvider)
        .add(position.programId, change);
    return resolveRunDay(
      run.program,
      [...run.changes, change],
      cycle: position.cycle,
      weekNumber: position.weekNumber,
      dayId: position.dayId,
    ).slots.firstWhereOrNull((slot) => slot.id == before.id);
  }

  /// Keeps [patch] for this workout only. When the change also went into
  /// the program ([programSlot], as it now plans today), today keeps only
  /// what it needs on top of that to read as [edited], so the program's
  /// word stands wherever it already says the same.
  Future<void> _patchToday(
    String slotId,
    Map<String, Object?> patch, {
    required Slot edited,
    Slot? programSlot,
  }) => write(() async {
    final workouts = ref.read(workoutRepositoryProvider);
    final workout = await workouts.find(workoutId);
    if (workout == null) return;
    final wanted = fieldsOf(edited);
    final planned = programSlot == null ? null : fieldsOf(programSlot);
    final kept = planned == null
        ? mergeSlotPatches(workout.slotPatches[slotId], patch)
        : {for (final key in changedFields(planned, wanted)) key: wanted[key]};
    await workouts.setSlotPatch(workoutId, slotId, kept);
  });
}
