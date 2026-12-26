import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/workout_providers.dart';
import '../../domain/free_workout/free_plan.dart';
import '../../domain/gym/taken_equipment.dart';
import '../../domain/model/routine.dart';
import '../../domain/model/slot.dart';
import '../../domain/model/workout.dart';
import '../../domain/plan/edit/day_edit.dart';
import '../../domain/workout_sheet.dart';
import '../../domain/workout_sheet/do_later.dart';
import '../../domain/workout_sheet/exercise_removal.dart';
import '../../domain/workout_sheet/exercise_swap.dart';
import '../../domain/workout_sheet/sheet_order.dart';
import 'workout_view.dart';

/// Whether [sheet] can be told to wait for its equipment: an exercise of
/// the plan with sets left, done with something somebody else can hold.
bool canSayTaken(WorkoutView view, ExerciseSheet sheet) {
  final exercise = view.exercises[sheet.exerciseId];
  return !view.isFinished &&
      sheet.slot != null &&
      !sheet.isSettled &&
      exercise != null &&
      takenNeedOf(exercise) != null;
}

/// A slot before another exercise took it over: enough to put it back.
class SwappedOut {
  const SwappedOut._({
    required this.sheet,
    required this.exercises,
    required this.planned,
    required this.changes,
  });

  final ExerciseSheet sheet;

  /// What the workout had for the slot, logged sets included.
  final List<WorkoutExercise> exercises;

  /// The slot in a free workout's own plan; `null` in a program's.
  final Slot? planned;

  /// What a program's workout had changed about the slot for itself.
  final Map<String, Object?>? changes;
}

/// The order of a workout before an exercise was put off.
class PutOff {
  const PutOff._({
    required this.sheet,
    required this.order,
    required this.places,
  });

  final ExerciseSheet sheet;

  /// The lifter's own order of a program's workout, if it had one.
  final List<String>? order;

  /// The places as they stood.
  final List<String> places;
}

/// Going on while somebody else is on the equipment of an exercise: with
/// another exercise for this workout, or with the next one first. Both
/// happen at one tap, so both can be undone.
mixin WorkoutTakenActions on AsyncNotifier<WorkoutView> {
  String get workoutId;

  /// Runs a write after the ones before it and lays the workout out again.
  Future<void> write(Future<void> Function() change);

  /// Opens the card of [key] and closes the others.
  void open(String? key);

  Future<void> swapExercise(
    ExerciseSheet sheet,
    String exerciseId, {
    required bool fromNowOn,
  });

  /// See `WorkoutPlanActions.orderExercises`.
  Future<void> orderExercises(List<String> places);

  /// Does the slot [from] in this workout as [to], another exercise, for
  /// the sets still to do (see [setsDoneBeforeSwap]); part of a [write].
  Future<void> putInSlot(Slot from, Slot to, {required bool isPlanned}) async {
    final session = ref.read(workoutSessionRepositoryProvider);
    // Read before the swap: it drops the rows nothing was logged in.
    final workout = await ref.read(workoutRepositoryProvider).find(workoutId);
    await session.setSlotExercise(
      workoutId,
      slotId: from.id,
      exerciseId: to.exerciseId,
      isPlanned: isPlanned,
    );
    if (workout == null) return;
    final done = setsDoneBeforeSwap(workout, from: from, to: to);
    if (done.isEmpty) return;
    await session.setRemovedSets(
      workoutId,
      exerciseId: to.exerciseId,
      slotId: from.id,
      removedSets: done,
    );
  }

  /// Does [exerciseId] instead of [sheet] in this workout. Returns what
  /// [undoSwap] needs.
  Future<SwappedOut> swapTaken(ExerciseSheet sheet, String exerciseId) async {
    final workout = state.requireValue.workout;
    final slotId = sheet.slot!.id;
    final before = SwappedOut._(
      sheet: sheet,
      exercises: exercisesOfRemoval(
        workout,
        exerciseId: sheet.exerciseId,
        slotId: slotId,
      ),
      planned: workout.isFree ? _slotIn(freePlanOf(workout), slotId) : null,
      changes: workout.slotPatches[slotId],
    );
    await swapExercise(sheet, exerciseId, fromNowOn: false);
    return before;
  }

  Slot? _slotIn(Routine plan, String slotId) =>
      plan.slots.firstWhereOrNull((slot) => slot.id == slotId);

  /// Puts back what [swapTaken] replaced. Sets logged since then are kept:
  /// the exercise comes back for what is left after them.
  Future<void> undoSwap(SwappedOut swapped) async {
    final slotId = swapped.sheet.slot!.id;
    final sheet = state.value?.sheets.firstWhereOrNull(
      (sheet) => sheet.slot?.id == slotId,
    );
    if (sheet == null) return;
    final loggedBefore = discardedSetCount(
      swapped.exercises.where((e) => e.exerciseId == sheet.exerciseId),
    );
    final logged = sheet.lines.where((line) => line.isLogged).length;
    if (logged > loggedBefore) {
      return swapExercise(sheet, swapped.sheet.exerciseId, fromNowOn: false);
    }
    await write(() async {
      final workouts = ref.read(workoutRepositoryProvider);
      final session = ref.read(workoutSessionRepositoryProvider);
      if (swapped.planned case final planned?) {
        final workout = await workouts.find(workoutId);
        if (workout == null) return;
        await workouts.setPlan(
          workoutId,
          updateSlot(freePlanOf(workout), planned),
        );
      } else {
        await workouts.setSlotPatch(workoutId, slotId, swapped.changes);
      }
      await session.removeExercise(
        workoutId,
        exerciseId: sheet.exerciseId,
        slotId: slotId,
      );
      await session.restoreExercises(workoutId, swapped.exercises);
    });
    open(swapped.sheet.key);
  }

  /// Puts [sheet] off and goes on with what [move] does first. Returns
  /// what [undoPutOff] needs.
  Future<PutOff> putOff(ExerciseSheet sheet, LaterMove move) async {
    final view = state.requireValue;
    final before = PutOff._(
      sheet: sheet,
      order: view.workout.exerciseOrder,
      places: [
        for (final block in reorderBlocks(view.sheets))
          for (final sheet in block) sheetPlace(sheet),
      ],
    );
    open(move.first.first.key);
    await orderExercises(move.places);
    return before;
  }

  /// Puts the exercises back in the order they had before [putOff].
  Future<void> undoPutOff(PutOff before) async {
    open(before.sheet.key);
    if (state.value?.workout.isFree ?? false) {
      return orderExercises(before.places);
    }
    await write(
      () => ref
          .read(workoutRepositoryProvider)
          .setExerciseOrder(workoutId, before.order),
    );
  }
}
