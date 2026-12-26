import 'package:collection/collection.dart';

import '../cardio/cardio_plan.dart';
import '../model/routine.dart';
import '../model/slot.dart';
import '../program_resolver.dart';
import 'eased_cardio.dart';
import 'workout_readiness.dart';

/// Planned cardio eased on a `lighter` day (docs/wellness/READINESS_PLAN.md
/// §11.5), for one started workout: the cardio slots' set lists before
/// ([before], what the mark records for *Undo*) and the new patches or
/// plan.
typedef CardioEasing = ({
  Map<String, Map<String, Object?>> before,
  Map<String, Map<String, Object?>>? patches,
  Routine? plan,
});

/// Whether [slot] is cardio: logged by time and distance.
bool isCardioSlot(Slot slot) => slot.inputMode == SetInputMode.distance;

/// The cardio of [day] eased as [easedCardioSets] says: for a program day
/// as new slot [patches] (merged over the workout's own, counted from the
/// slot as they have it), for a free workout ([free]) as a new plan.
/// Nothing in it when no cardio slot changes.
CardioEasing easeCardio({
  required Routine day,
  required bool free,
  Map<String, Map<String, Object?>> patches = const {},
}) {
  final before = <String, Map<String, Object?>>{};
  final eased = <String, Slot>{};
  for (final slot in day.slots.where(isCardioSlot)) {
    final current = free ? slot : applySlotPatch(slot, patches[slot.id]);
    final sets = easedCardioSets(current.sets);
    if (sets == null) continue;
    before[slot.id] = setGroups(current);
    eased[slot.id] = Slot(
      id: slot.id,
      exerciseId: slot.exerciseId,
      inputMode: slot.inputMode,
      sets: sets,
    );
  }
  if (eased.isEmpty) return (before: const {}, patches: null, plan: null);
  if (free) {
    return (
      before: before,
      patches: null,
      plan: day.copyWith(
        slots: [
          for (final slot in day.slots)
            eased[slot.id] == null
                ? slot
                : withSetGroups(slot, setGroups(eased[slot.id]!)),
        ],
      ),
    );
  }
  return (
    before: before,
    patches: {
      ...patches,
      for (final MapEntry(:key, :value) in eased.entries)
        key: {...?patches[key], ...setGroups(value)},
    },
    plan: null,
  );
}

/// What *Undo* after the start puts back of the cardio (§11.3): each slot
/// of [before] (the mark's record) gets its set lists back. For a program
/// day the lists leave the patch when they are the day's own; for a free
/// workout the plan is [day] with them.
({Map<String, Map<String, Object?>>? patches, Routine? plan}) undoneCardio({
  required Map<String, Map<String, Object?>> before,
  required Routine day,
  required bool free,
  Map<String, Map<String, Object?>> patches = const {},
}) {
  if (before.isEmpty) return (patches: null, plan: null);
  if (free) {
    return (
      patches: null,
      plan: day.copyWith(
        slots: [
          for (final slot in day.slots)
            before[slot.id] == null
                ? slot
                : withSetGroups(slot, before[slot.id]!),
        ],
      ),
    );
  }
  final out = {...patches};
  for (final slot in day.slots) {
    final groups = before[slot.id];
    if (groups == null) continue;
    final patch = {...?patches[slot.id], ...groups};
    if (const DeepCollectionEquality().equals(groups, setGroups(slot))) {
      groups.keys.forEach(patch.remove);
    }
    if (patch.isEmpty) {
      out.remove(slot.id);
    } else {
      out[slot.id] = patch;
    }
  }
  return (patches: out, plan: null);
}

/// The set lists of [slot] as `Slot.toJson` writes them.
Map<String, Object?> setGroups(Slot slot) {
  final json = slot.toJson();
  return {
    for (final key in const ['warmups', 'sets', 'extensions']) key: json[key],
  };
}

/// [slot] with its set lists replaced by [groups].
Slot withSetGroups(Slot slot, Map<String, Object?> groups) =>
    Slot.fromJson({...slot.toJson(), ...groups});

/// What easing changed in the cardio of a workout marked [mark], read from
/// the first of its [slots] the mark recorded whose sets, before and now,
/// are a structured session; `null` when there is none.
CardioEaseChange? cardioEaseChangeOf(
  WorkoutReadiness? mark,
  Iterable<Slot> slots,
) {
  if (mark == null || mark.cardio.isEmpty) return null;
  for (final slot in slots) {
    final groups = mark.cardio[slot.id];
    if (groups == null) continue;
    final before = segmentsOf(withSetGroups(slot, groups).sets);
    final now = segmentsOf(slot.sets);
    if (before == null || now == null) continue;
    final change = cardioEaseChange(before, now);
    if (change != null) return change;
  }
  return null;
}
