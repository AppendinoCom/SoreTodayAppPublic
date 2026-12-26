import '../model/planned_set.dart';
import '../model/previous_performance.dart';
import '../model/routine.dart';
import '../model/slot.dart';
import '../model/workout.dart';
import '../plan/edit/day_edit.dart';
import '../plan/edit/slot_edit.dart';

/// The plan a free workout is trained by: the one it carries, or an empty
/// one for a workout that started from nothing.
Routine freePlanOf(Workout workout) =>
    workout.plan ?? Routine(id: workout.id, name: workout.name ?? '');

/// How many working sets an exercise added during a workout starts with:
/// as many as the lifter did of it last time, three when it is new to them.
int addedSetCount(
  PreviousPerformance? previous, {
  SetInputMode inputMode = SetInputMode.numeric,
}) {
  final lastTime =
      previous?.sets.where((set) => set.type == SetType.working).length ?? 0;
  if (lastTime > 0) return lastTime.clamp(1, 8);
  // A run or a ride is mostly one set.
  return inputMode == SetInputMode.distance ? 1 : 3;
}

/// The slot of an exercise added during a workout: plain working sets
/// without a rep target or an effort target. What the lifter did last time
/// shows next to each set, so nothing has to be guessed here.
Slot addedSlot({
  required String id,
  required String exerciseId,
  SetInputMode inputMode = SetInputMode.numeric,
  PreviousPerformance? previous,
}) => Slot(
  id: id,
  exerciseId: exerciseId,
  inputMode: inputMode,
  sets: [
    for (var i = 0; i < addedSetCount(previous, inputMode: inputMode); i++)
      const PlannedSet(),
  ],
);

/// The plan with one more set of [type] on the slot: a working set like
/// the last one, one more warm-up, or another set extension of that kind.
Routine withAddedSet(Routine plan, String slotId, SetType type) {
  final slot = plan.slots.where((slot) => slot.id == slotId).firstOrNull;
  if (slot == null) return plan;
  return updateSlot(plan, switch (type) {
    SetType.working => addWorkingSet(slot),
    SetType.warmup => setWarmupCount(
      slot,
      SlotSets.of(slot).warmups.length + 1,
    ),
    _ => addIntensitySet(slot, type),
  });
}

/// The plan without the last set of [type] of the slot.
Routine withoutLastSet(Routine plan, String slotId, SetType type) {
  final slot = plan.slots.where((slot) => slot.id == slotId).firstOrNull;
  final last = slot?.sets.lastIndexWhere((set) => set.type == type) ?? -1;
  if (slot == null || last < 0) return plan;
  final sets = SlotSets.of(slot);
  return updateSlot(plan, switch (type) {
    SetType.warmup => withSets(slot, warmups: [...sets.warmups]..removeLast()),
    SetType.working => withSets(slot, working: [...sets.working]..removeLast()),
    _ => withSets(slot, intensity: _withoutLastOf(sets.intensity, type)),
  });
}

List<PlannedSet> _withoutLastOf(List<PlannedSet> sets, SetType type) {
  final last = sets.lastIndexWhere((set) => set.type == type);
  return [...sets]..removeAt(last);
}

/// The routine a free workout amounts to, to keep under [id] and [name]:
/// its plan with the exercises that were really done in each slot, then
/// whatever was trained outside the plan with as many sets as were logged.
Routine routineOfWorkout(
  Workout workout, {
  required String id,
  required String name,
  required String Function() newSlotId,
}) {
  final plan = freePlanOf(workout);
  final slotIds = {for (final slot in plan.slots) slot.id};
  return Routine(
    id: id,
    name: name.trim(),
    progression: plan.progression,
    effort: plan.effort,
    note: plan.note,
    slots: [
      for (final slot in plan.slots) _asDone(slot, workout),
      for (final exercise in workout.exercises)
        if (!slotIds.contains(exercise.slotId) && exercise.sets.isNotEmpty)
          Slot(
            id: newSlotId(),
            exerciseId: exercise.exerciseId,
            inputMode: exercise.sets.any((set) => set.meters != null)
                ? SetInputMode.distance
                : exercise.sets.any((set) => set.weightText != null)
                ? SetInputMode.text
                : SetInputMode.numeric,
            sets: [for (final set in exercise.sets) PlannedSet(type: set.type)],
          ),
    ],
  );
}

/// The slot with the exercise the workout has for it, when that is
/// another one than the plan's.
Slot _asDone(Slot slot, Workout workout) {
  final done = workout.exercises
      .where((exercise) => exercise.slotId == slot.id)
      .lastOrNull;
  return done == null || done.exerciseId == slot.exerciseId
      ? slot
      : withExercise(slot, done.exerciseId, inputMode: slot.inputMode);
}

/// Whether two routines differ in what a lifter would call their shape:
/// which exercises, in which order, with how many sets of each kind.
bool hasOtherShape(Routine a, Routine b) {
  if (a.slots.length != b.slots.length) return true;
  for (final (index, slot) in a.slots.indexed) {
    final other = b.slots[index];
    if (slot.exerciseId != other.exerciseId) return true;
    for (final type in SetType.values) {
      if (_count(slot, type) != _count(other, type)) return true;
    }
  }
  return false;
}

int _count(Slot slot, SetType type) =>
    slot.sets.where((set) => set.type == type).length;

/// The plan to train [workout] again by, as a free workout: the exercises
/// it holds sets for, with as many sets of each kind, under [name]. A free
/// workout of a routine keeps that routine's id, so it counts as one more
/// of it; any other gets [newId]. Empty when nothing was logged.
Routine repeatPlanOf(
  Workout workout, {
  required String name,
  required String Function() newId,
}) {
  final routineId = workout.isFree ? workout.routineId : null;
  final plan = workout.isFree ? workout : _withoutPlan(workout);
  final done = routineOfWorkout(
    plan,
    id: routineId ?? newId(),
    name: name,
    newSlotId: newId,
  );
  return done.copyWith(
    slots: [
      for (final slot in done.slots)
        if (plan.exercises.any(
          (e) => e.sets.isNotEmpty && e.exerciseId == slot.exerciseId,
        ))
          slot,
    ],
  );
}

/// A program workout trained again as a free one: its exercises alone,
/// without the plan of the program day.
Workout _withoutPlan(Workout workout) => Workout(
  id: workout.id,
  startedAt: workout.startedAt,
  exercises: [
    for (final exercise in workout.exercises)
      WorkoutExercise(exerciseId: exercise.exerciseId, sets: exercise.sets),
  ],
);
