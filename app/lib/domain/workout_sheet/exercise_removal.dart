import '../model/workout.dart';

/// The field of a workout's slot patch (`Workout.slotPatches`) that takes
/// the slot out of that workout: `true` while the lifter has removed it.
///
/// Removed is not skipped. A skipped exercise stays in the workout, shown
/// as passed over; a removed one was never part of the session: it has no
/// card, nothing of it is logged, and the program, the run's later days
/// and its other workouts keep it.
const removedSlotField = 'removed';

/// Whether [patch] takes its slot out of the workout.
bool isRemovedSlot(Map<String, Object?>? patch) =>
    patch?[removedSlotField] == true;

/// [patches] with [slotId] taken out of the workout. Its other changes for
/// the workout stay, so putting it back brings them back too.
Map<String, Map<String, Object?>> withSlotRemoved(
  Map<String, Map<String, Object?>> patches,
  String slotId,
) => {
  ...patches,
  slotId: {...?patches[slotId], removedSlotField: true},
};

/// [patches] with [slotId] back in the workout, as it was before
/// [withSlotRemoved].
Map<String, Map<String, Object?>> withSlotRestored(
  Map<String, Map<String, Object?>> patches,
  String slotId,
) {
  final kept = {...?patches[slotId]}..remove(removedSlotField);
  return {
    for (final MapEntry(:key, :value) in patches.entries)
      if (key != slotId) key: value,
    if (kept.isNotEmpty) slotId: kept,
  };
}

/// What of [workout] goes with one of its exercises: for a slot of the
/// plan ([slotId]) everything done for it, a swapped-out exercise's sets
/// included; for an exercise outside the plan, that exercise.
List<WorkoutExercise> exercisesOfRemoval(
  Workout workout, {
  required String exerciseId,
  String? slotId,
}) => [
  for (final exercise in workout.exercises)
    if (slotId != null
        ? exercise.slotId == slotId
        : exercise.slotId == null && exercise.exerciseId == exerciseId)
      exercise,
];

/// How many logged sets taking [exercises] out of a workout throws away.
int discardedSetCount(Iterable<WorkoutExercise> exercises) =>
    exercises.fold(0, (count, exercise) => count + exercise.sets.length);
