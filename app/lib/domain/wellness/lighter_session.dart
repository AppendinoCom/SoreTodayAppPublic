import 'package:collection/collection.dart';

import '../model/planned_set.dart';
import '../model/slot.dart';
import '../program_resolver.dart';
import 'readiness_plan_rules.dart';

/// *Go lighter* on a Low Readiness day (docs/WELLNESS.md §3.4), for one
/// workout: one more rep in reserve on the working sets of [slot] that
/// have a RIR target; sets without one are not given one. Warm-ups stay.
Slot withOneMoreInReserve(Slot slot) =>
    _withRirChange(slot, ReadinessPlanRules.lighterRirAdd);

/// [withOneMoreInReserve] taken back: one rep in reserve less on the
/// working sets of [slot] that have a RIR target, never under 0.
Slot withOneLessInReserve(Slot slot) =>
    _withRirChange(slot, -ReadinessPlanRules.lighterRirAdd);

Slot _withRirChange(Slot slot, int change) {
  if (!slot.sets.any(_hasRirTarget)) return slot;
  return Slot.fromJson({
    ...slot.toJson(),
    ..._setGroups(
      Slot(
        id: slot.id,
        exerciseId: slot.exerciseId,
        sets: [
          for (final set in slot.sets)
            _hasRirTarget(set)
                ? PlannedSet.fromJson({
                    ...set.toJson(),
                    'rir': set.rir! + change < 0 ? 0 : set.rir! + change,
                  })
                : set,
        ],
      ),
    ),
  });
}

bool _hasRirTarget(PlannedSet set) =>
    set.type == SetType.working && set.rir != null;

/// The set lists of a slot as `Slot.toJson` writes them.
Map<String, Object?> _setGroups(Slot slot) {
  final json = slot.toJson();
  return {
    for (final key in const ['warmups', 'sets', 'extensions']) key: json[key],
  };
}

/// The patch (`Workout.slotPatches`) that gives a program day's [slot] one
/// more rep in reserve for this workout only; `null` when no working set
/// has a RIR target. Merged over [existing], the slot's patch so far, and
/// counted from the slot as that patch has it.
Map<String, Object?>? oneMoreInReservePatch(
  Slot slot, [
  Map<String, Object?>? existing,
]) {
  final patched = applySlotPatch(slot, existing);
  final lighter = withOneMoreInReserve(patched);
  if (identical(lighter, patched)) return null;
  return {...?existing, ..._setGroups(lighter)};
}

/// [oneMoreInReservePatch] taken back from [existing], the slot's patch
/// now: one rep in reserve less. The set lists leave the patch when they
/// are the day's own again; `null` when nothing is left of it.
Map<String, Object?>? oneLessInReservePatch(
  Slot slot,
  Map<String, Object?>? existing,
) {
  if (existing == null) return null;
  final less = withOneLessInReserve(applySlotPatch(slot, existing));
  final groups = _setGroups(less);
  final patch = {...existing, ...groups};
  if (const DeepCollectionEquality().equals(groups, _setGroups(slot))) {
    groups.keys.forEach(patch.remove);
  }
  return patch.isEmpty ? null : patch;
}
