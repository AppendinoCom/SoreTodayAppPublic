import '../model/effort_tracking.dart';
import '../model/routine.dart';
import '../plan/without_effort.dart';
import '../program_resolver.dart';
import 'exercise_removal.dart';

/// [day] with what the lifter changed about its exercises for one workout
/// only (`Workout.slotPatches`). A slot the lifter removed from the
/// workout is left out (see `isRemovedSlot`); so is a patch of a slot the
/// day no longer has.
Routine withWorkoutChanges(
  Routine day,
  Map<String, Map<String, Object?>> patches,
) {
  if (patches.isEmpty) return day;
  return day.copyWith(
    slots: [
      for (final slot in day.slots)
        if (!isRemovedSlot(patches[slot.id]))
          applySlotPatch(slot, patches[slot.id]),
    ],
  );
}

/// The plan a workout is shown and trained by: [planned] as it is where
/// effort is tracked ([tracksEffort]), and without effort targets where it
/// is not, so no set asks for a RIR, on the phone or on the watch.
Routine? shownPlan(Routine? planned, {required bool tracksEffort}) =>
    planned == null || tracksEffort ? planned : withoutEffort(planned);

/// Whether a workout tracks effort: as its program ([programEffort]) or
/// the routine it carries ([routineEffort]) chose, else as the app's
/// [setting] says.
bool workoutTracksEffort({
  required bool setting,
  EffortTracking? programEffort,
  EffortTracking? routineEffort,
}) => tracksEffort(setting: setting, own: programEffort ?? routineEffort);
