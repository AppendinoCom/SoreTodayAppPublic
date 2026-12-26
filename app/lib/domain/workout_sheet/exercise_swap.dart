import '../free_workout/free_plan.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/slot.dart';
import '../model/workout.dart';
import '../plan/set_edits.dart';
import '../program_resolver.dart';

/// The slot patch that swaps the exercise of [slot] for [exerciseId],
/// keeping the slot's sets. The slot's own coaching note goes, so the note
/// of the new exercise shows, and percentages count from the maximum of
/// the new one.
Map<String, Object?> swapExercisePatch(String exerciseId, {Slot? slot}) => {
  'exercise': exerciseId,
  'note': null,
  if (slot?.percentOf != null) 'percentOf': null,
};

/// What [measurePatch] writes besides the sets.
const _measureKeys = {'input', 'technique', 'percentOf'};

/// The slot patch that has [exercise] logged in [slot] the way the lifter
/// said it is measured; empty where the slot is logged that way already.
/// Only an exercise of their own says so for sure: any other one is logged
/// as the plan has it.
///
/// Between repetitions and time or distance the targets of the sets mean
/// nothing, so only how many there are and their rests stay.
Map<String, Object?> measurePatch(Slot slot, Exercise? exercise) {
  if (exercise == null || !exercise.isCustom) return const {};
  final from = slot.inputMode;
  final to = exercise.inputMode ?? SetInputMode.numeric;
  if (to == from || (to.isLoadText && from.isLoadText)) return const {};
  final input = {'input': to == SetInputMode.numeric ? null : to.name};
  if (_countsReps(from) && _countsReps(to)) return input;
  final plain = Slot(
    id: slot.id,
    exerciseId: exercise.id,
    sets: _plainSets(slot, to),
  ).toJson();
  return {
    for (final key in _measureKeys) key: null,
    ...input,
    for (final key in setFieldKeys) key: plain[key],
  };
}

bool _countsReps(SetInputMode mode) =>
    mode != SetInputMode.time && mode != SetInputMode.distance;

/// The warm-ups and working sets of [slot] without their targets. The
/// parts of a cardio session are no sets of anything else: [to] starts
/// with as many as an exercise added to a workout.
List<PlannedSet> _plainSets(Slot slot, SetInputMode to) {
  final sets = [
    if (slot.inputMode != SetInputMode.distance)
      for (final set in slot.sets)
        if (set.type == SetType.warmup || set.type == SetType.working)
          PlannedSet(type: set.type, restSeconds: set.restSeconds),
  ];
  if (sets.any((set) => set.type == SetType.working)) return sets;
  return List.filled(addedSetCount(null, inputMode: to), const PlannedSet());
}

/// A workout's own changes to a slot ([today], laid over the slot as it is
/// [planned]) once [exercise] takes the slot over. A measure in them, with
/// its sets, was for the exercise that goes; the new one brings its own.
Map<String, Object?> changesAfterSwap(
  Map<String, Object?>? today, {
  required Slot planned,
  required Exercise? exercise,
}) {
  final left = {...?today};
  if (left.containsKey('input')) {
    left.removeWhere(
      (key, _) => _measureKeys.contains(key) || setFieldKeys.contains(key),
    );
  }
  return {...left, ...measurePatch(applySlotPatch(planned, left), exercise)};
}

/// The sets another exercise does not have to do when it takes over the
/// slot [from] in the middle of [workout] and does it as [to]: those logged
/// with another exercise of the slot, and those the lifter had taken out of
/// it. In the form of `WorkoutExercise.removedSets`; sets beyond the plan
/// belong to the exercise they were added to.
///
/// Empty when no set that counts would be left: who swaps a finished
/// exercise wants to do it once more another way. Empty for cardio too,
/// whose phases belong together.
Map<SetType, List<int>> setsDoneBeforeSwap(
  Workout workout, {
  required Slot from,
  required Slot to,
}) {
  if (from.inputMode == SetInputMode.distance ||
      to.inputMode == SetInputMode.distance) {
    return const {};
  }
  final own = <(SetType, int)>{};
  final done = <(SetType, int)>{};
  for (final exercise in workout.exercises) {
    if (exercise.slotId != from.id) continue;
    (exercise.exerciseId == to.exerciseId ? own : done).addAll([
      for (final set in exercise.sets) (set.type, set.index),
    ]);
    for (final MapEntry(:key, :value) in exercise.removedSets.entries) {
      done.addAll([for (final index in value) (key, index)]);
    }
  }
  final counts = <SetType, int>{};
  final removed = <SetType, List<int>>{};
  var isAnyLeft = false;
  for (final PlannedSet(:type) in to.sets) {
    final index = counts.update(type, (last) => last + 1, ifAbsent: () => 0);
    if (own.contains((type, index))) continue;
    if (done.contains((type, index))) {
      removed.putIfAbsent(type, () => []).add(index);
    } else if (type != SetType.warmup) {
      isAnyLeft = true;
    }
  }
  return isAnyLeft ? removed : const {};
}
