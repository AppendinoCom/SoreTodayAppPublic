import '../../model/routine.dart';
import '../../model/slot.dart';
import '../../program_resolver.dart';

Routine renameDay(Routine day, String name) => day.copyWith(name: name.trim());

/// Moves the slot at [from] so that it ends up at index [to]. A superset
/// is a run of neighbours: a slot put between two members of one joins it,
/// and a slot taken away from its own leaves it.
Routine moveSlot(Routine day, int from, int to) {
  final slots = [...day.slots];
  final slot = slots.removeAt(from);
  final at = to.clamp(0, slots.length);
  final above = at > 0 ? slots[at - 1].supersetGroup : null;
  final below = at < slots.length ? slots[at].supersetGroup : null;
  final own = slot.supersetGroup;
  final group = above != null && above == below
      ? above
      : (own != null && (own == above || own == below) ? own : null);
  slots.insert(at, group == own ? slot : _grouped(slot, group));
  return _withoutLonelyGroup(_withSlots(day, slots), own);
}

/// Adds a slot at the end, or at index [at].
Routine addSlot(Routine day, Slot slot, {int? at}) {
  assert(day.slots.every((s) => s.id != slot.id), 'slot id taken: ${slot.id}');
  final slots = [...day.slots];
  slots.insert((at ?? slots.length).clamp(0, slots.length), slot);
  return _withSlots(day, slots);
}

/// Takes a slot out. A superset it leaves with one exercise is no superset
/// any more.
Routine removeSlot(Routine day, String slotId) {
  final removed = day.slots.where((slot) => slot.id == slotId).firstOrNull;
  if (removed == null) return day;
  return _withoutLonelyGroup(
    _withSlots(day, [
      for (final slot in day.slots)
        if (slot.id != slotId) slot,
    ]),
    removed.supersetGroup,
  );
}

/// Puts [slot] in place of the slot with its id.
Routine updateSlot(Routine day, Slot slot) => _withSlots(day, [
  for (final current in day.slots) current.id == slot.id ? slot : current,
]);

/// Whether the slot has a neighbour below it that it is not grouped with.
bool canGroupWithNext(Routine day, String slotId) {
  final index = day.slots.indexWhere((slot) => slot.id == slotId);
  if (index < 0 || index + 1 >= day.slots.length) return false;
  final group = day.slots[index].supersetGroup;
  return group == null || group != day.slots[index + 1].supersetGroup;
}

/// Makes the slot and the one below it a superset. A slot that is in a
/// superset already takes its neighbour in; two supersets become one.
Routine groupWithNext(Routine day, String slotId) {
  if (!canGroupWithNext(day, slotId)) return day;
  final index = day.slots.indexWhere((slot) => slot.id == slotId);
  final upper = day.slots[index], lower = day.slots[index + 1];
  final group =
      upper.supersetGroup ?? lower.supersetGroup ?? _freeGroupName(day);
  final merged = lower.supersetGroup;
  return _withSlots(day, [
    for (final slot in day.slots)
      slot.id == upper.id ||
              slot.id == lower.id ||
              (merged != null && slot.supersetGroup == merged)
          ? _grouped(slot, group)
          : slot,
  ]);
}

/// Takes the slot out of its superset.
Routine ungroup(Routine day, String slotId) {
  final slot = day.slots.where((slot) => slot.id == slotId).firstOrNull;
  final group = slot?.supersetGroup;
  if (slot == null || group == null) return day;
  return _withoutLonelyGroup(updateSlot(day, _grouped(slot, null)), group);
}

Routine _withSlots(Routine day, List<Slot> slots) => day.copyWith(slots: slots);

Slot _grouped(Slot slot, String? group) => applySlotPatch(slot, {
  'superset': group,
  if (group == null) 'supersetRest': null,
});

Routine _withoutLonelyGroup(Routine day, String? group) {
  if (group == null) return day;
  final members = day.slots.where((slot) => slot.supersetGroup == group);
  return members.length == 1
      ? updateSlot(day, _grouped(members.single, null))
      : day;
}

/// `A`, `B`... the first letter no superset of the day carries yet.
String _freeGroupName(Routine day) {
  final taken = {for (final slot in day.slots) ?slot.supersetGroup};
  for (var code = 'A'.codeUnitAt(0); code <= 'Z'.codeUnitAt(0); code++) {
    final name = String.fromCharCode(code);
    if (!taken.contains(name)) return name;
  }
  return 'S${taken.length + 1}';
}
