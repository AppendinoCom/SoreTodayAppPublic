import 'package:collection/collection.dart';

import '../../model/program.dart';
import '../../model/slot.dart';
import '../../model/slot_change.dart';
import '../../program_resolver.dart';
import '../edit/day_weeks.dart';
import '../edit/program_parts.dart';
import '../set_edits.dart';

const _equality = DeepCollectionEquality();

/// What a swap copied along with the sets of its week.
const _copiedKeys = {'technique', 'restNote', 'input'};

/// The lifter's [swaps] without the sets they only copied from the plan.
///
/// A swap of the old app holds the whole list of sets of the week it was
/// made in, for every week after it. Nothing a newer version corrects in
/// the slot would get past such a list. So a list the plan has itself in
/// some week goes, and the swapped exercise follows the plan's sets; one
/// the lifter changed is kept as the change it is, which each week lays
/// over its own sets (see `applySetEdits`).
///
/// [plans] are the versions the swaps were made on, the lifter's own
/// first. Swaps of the slots in [left] stay as they are.
List<SlotChange> withoutCopiedSets(
  List<SlotChange> swaps, {
  required List<Program> plans,
  Set<String> left = const {},
}) => [
  for (final swap in swaps)
    if (swap.patch case final patch?
        when !left.contains(swap.slotId) &&
            patch.keys.any(setFieldKeys.contains))
      _following(swap, patch, _plannedSlots(plans, swap))
    else
      swap,
];

/// The slot of [swap] in every week of [plans], the week it was made in
/// first.
List<Slot> _plannedSlots(List<Program> plans, SlotChange swap) {
  Slot? slotOf(Program program, int week) {
    if (week > weekCountOf(program)) return null;
    for (final day in program.days) {
      if (!day.slots.any((slot) => slot.id == swap.slotId)) continue;
      return resolveProgramDay(
        program,
        week,
        day.id,
      ).slots.firstWhereOrNull((slot) => slot.id == swap.slotId);
    }
    return null;
  }

  return [
    for (final plan in plans) ?slotOf(plan, swap.weekNumber),
    for (final plan in plans)
      for (var week = 1; week <= weekCountOf(plan); week++) ?slotOf(plan, week),
  ];
}

SlotChange _following(
  SlotChange swap,
  Map<String, Object?> patch,
  List<Slot> planned,
) {
  if (planned.isEmpty) return swap;
  final source = planned.firstWhereOrNull(
    (slot) => setEditsBetween(slot, applySlotPatch(slot, patch)).isEmpty,
  );
  final from = source ?? planned.first;
  final edits = setEditsBetween(from, applySlotPatch(from, patch));
  final fields = fieldsOf(from);
  return SlotChange(
    slotId: swap.slotId,
    cycle: swap.cycle,
    weekNumber: swap.weekNumber,
    dayId: swap.dayId,
    changedAt: swap.changedAt,
    patch: {
      for (final MapEntry(:key, :value) in patch.entries)
        if (!setFieldKeys.contains(key) && key != setEditsKey)
          if (!_copiedKeys.contains(key) ||
              !_equality.equals(value, fields[key]))
            key: value,
      if (edits.isNotEmpty) setEditsKey: edits,
    },
  );
}
