import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/providers.dart';
import '../../data/routine_providers.dart';
import '../../data/workout_providers.dart';
import '../../domain/free_workout/free_plan.dart';
import '../../domain/model/exercise.dart';
import '../../domain/model/routine.dart';
import '../../domain/model/slot.dart';
import '../../domain/model/workout.dart';
import '../../domain/plan/edit/day_edit.dart';
import '../../domain/workout_sheet.dart';
import '../../domain/workout_sheet/exercise_removal.dart';
import '../../domain/workout_sheet/sheet_order.dart';
import '../../domain/workout_sheet/sheet_progress.dart';
import 'workout_view.dart';

/// What the summary of a finished workout can offer to do with a routine.
enum RoutineOffer {
  /// A workout without a routine: keep it as one.
  save,

  /// A workout from a routine that came out differently: take that over.
  update,
}

/// Whether [sheet] can be taken out of the workout of [view]: an exercise
/// of its plan or one the lifter added, logged or not, while the workout
/// can be changed. What is left of a slot's exercise after a swap goes
/// with its slot.
bool canRemoveExercise(WorkoutView view, ExerciseSheet sheet) =>
    !view.isReadOnly &&
    (sheet.slot != null || (!view.isFree && sheet.isOutsidePlan));

/// What [WorkoutPlanActions.removeExercise] took out of a workout: enough
/// to put it back.
class RemovedExercise {
  const RemovedExercise._({
    required this.slotId,
    required this.exercises,
    required this.plan,
  });

  /// The slot of the plan it was done for; `null` for one added outside.
  final String? slotId;

  /// What was done of it in the workout, logged sets included.
  final List<WorkoutExercise> exercises;

  /// A free workout's own plan before the change; `null` in a program's.
  final Routine? plan;
}

/// Changing what a workout consists of while training it.
///
/// A workout outside a program carries its own plan, so there an exercise
/// joins the plan, leaves it or moves within it. In a workout of a program
/// the plan is the program's: an added exercise stands outside it.
mixin WorkoutPlanActions on AsyncNotifier<WorkoutView> {
  String get workoutId;

  /// Runs a write after the ones before it and lays the workout out again.
  Future<void> write(Future<void> Function() change);

  /// Opens the card of [key] and closes the others.
  void open(String? key);

  DateTime get _clock => ref.read(clockProvider)();

  /// Rewrites the plan of a free workout. The plan is read when the write
  /// has its turn, so two quick edits build on each other.
  Future<void> editPlan(Routine Function(Routine plan) change) =>
      write(() async {
        final workouts = ref.read(workoutRepositoryProvider);
        final workout = await workouts.find(workoutId);
        if (workout == null || !workout.isFree) return;
        await workouts.setPlan(workoutId, change(freePlanOf(workout)));
      });

  /// Puts [exercise] at the end of the workout with a few working sets to
  /// fill in: as many as were done of it last time.
  Future<void> addExercise(Exercise exercise) async {
    final workout = state.requireValue.workout;
    final performances = await ref
        .read(workoutRepositoryProvider)
        .previousPerformances(
          {exercise.id},
          before: workout.startedAt,
          exceptWorkoutId: workout.id,
        );
    final previous = performances[exercise.id];
    if (!ref.mounted) return;
    if (!workout.isFree) {
      await write(
        () => ref
            .read(workoutSessionRepositoryProvider)
            .addExercise(
              workoutId,
              exerciseId: exercise.id,
              setCount: addedSetCount(
                previous,
                inputMode: exercise.inputMode ?? SetInputMode.numeric,
              ),
            ),
      );
      return open('/${exercise.id}');
    }
    final slot = addedSlot(
      id: const Uuid().v7(),
      exerciseId: exercise.id,
      inputMode: exercise.inputMode ?? SetInputMode.numeric,
      previous: previous,
    );
    await editPlan((plan) => addSlot(plan, slot));
    open('${slot.id}/${exercise.id}');
  }

  /// Takes [sheet] out of this workout, with whatever was logged of it
  /// (see `exercisesOfRemoval`). A free workout's plan loses the slot; a
  /// program day keeps it and only this workout leaves it out (see
  /// `withSlotRemoved`). Returns what undoes it, or `null` when [sheet]
  /// cannot be removed (see [canRemoveExercise]).
  Future<RemovedExercise?> removeExercise(ExerciseSheet sheet) async {
    final view = state.value;
    if (view == null || !canRemoveExercise(view, sheet)) return null;
    if (view.openKey == sheet.key) open(nextSheetKey(view.sheets, sheet.key));
    final slotId = sheet.slot?.id;
    RemovedExercise? removed;
    await write(() async {
      final workouts = ref.read(workoutRepositoryProvider);
      final workout = await workouts.find(workoutId);
      if (workout == null) return;
      removed = RemovedExercise._(
        slotId: slotId,
        exercises: exercisesOfRemoval(
          workout,
          exerciseId: sheet.exerciseId,
          slotId: slotId,
        ),
        plan: workout.isFree ? freePlanOf(workout) : null,
      );
      await ref
          .read(workoutSessionRepositoryProvider)
          .removeExercise(
            workoutId,
            exerciseId: sheet.exerciseId,
            slotId: slotId,
          );
      if (slotId == null) return;
      await (workout.isFree
          ? workouts.setPlan(workoutId, removeSlot(freePlanOf(workout), slotId))
          : workouts.setSlotPatches(
              workoutId,
              withSlotRemoved(workout.slotPatches, slotId),
            ));
    });
    return removed;
  }

  /// Puts back what [removeExercise] took out, logged sets included.
  Future<void> restoreExercise(RemovedExercise removed) => write(() async {
    final workouts = ref.read(workoutRepositoryProvider);
    final workout = await workouts.find(workoutId);
    if (workout == null) return;
    if (removed.slotId case final slotId?) {
      await (removed.plan == null
          ? workouts.setSlotPatches(
              workoutId,
              withSlotRestored(workout.slotPatches, slotId),
            )
          : workouts.setPlan(workoutId, removed.plan!));
    }
    await ref
        .read(workoutSessionRepositoryProvider)
        .restoreExercises(workoutId, removed.exercises);
  });

  /// Puts the workout's exercises in the order of [places] (see
  /// `sheetPlace`). A free workout's plan takes the order. A day of a
  /// program stays as the program has it: only this workout keeps it.
  Future<void> orderExercises(List<String> places) async {
    final workout = state.value?.workout;
    if (workout == null) return;
    if (workout.isFree) {
      return editPlan((plan) => withSlotOrder(plan, places));
    }
    await write(
      () => ref
          .read(workoutRepositoryProvider)
          .setExerciseOrder(workoutId, places),
    );
  }

  /// The routine the workout amounts to, under [id] and [name].
  Routine _asRoutine({required String id, required String name}) =>
      routineOfWorkout(
        state.requireValue.workout,
        id: id,
        name: name,
        newSlotId: const Uuid().v7,
      );

  /// What a finished free workout can do for the lifter's routines: become
  /// one, or bring the one it started from up to what was trained.
  Future<RoutineOffer?> routineOffer() async {
    final workout = state.requireValue.workout;
    if (!workout.isFree) return null;
    final routineId = workout.routineId;
    final stored = routineId == null
        ? null
        : await ref.read(routineRepositoryProvider).find(routineId);
    final done = _asRoutine(id: stored?.id ?? '', name: stored?.name ?? '');
    if (done.slots.isEmpty) return null;
    if (stored == null) return RoutineOffer.save;
    return hasOtherShape(stored, done) ? RoutineOffer.update : null;
  }

  /// Keeps the workout as a new routine called [name]; from then on the
  /// workout counts as one of that routine.
  Future<void> saveAsRoutine(String name) async {
    final routine = _asRoutine(id: const Uuid().v7(), name: name);
    await ref.read(routineRepositoryProvider).save(routine, at: _clock);
    await write(
      () => ref
          .read(workoutRepositoryProvider)
          .setRoutine(workoutId, routineId: routine.id, name: routine.name),
    );
  }

  /// Makes the routine the workout started from read as it was trained.
  Future<void> updateRoutine() async {
    final routineId = state.requireValue.workout.routineId;
    if (routineId == null) return;
    final routines = ref.read(routineRepositoryProvider);
    final stored = await routines.find(routineId);
    if (stored == null) return;
    await routines.save(
      _asRoutine(id: stored.id, name: stored.name),
      at: _clock,
    );
  }
}
