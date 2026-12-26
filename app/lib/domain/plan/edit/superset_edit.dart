import '../../model/planned_set.dart';
import '../../model/routine.dart';
import '../../model/slot.dart';
import '../../program_resolver.dart';
import 'day_edit.dart';
import 'slot_edit.dart';

/// What the editor of a day lists as one row: an exercise on its own, or
/// a superset with its exercises in order. A superset is a run of
/// neighbouring slots of one group; the workout does them round by round
/// in that order.
class SlotBlock {
  const SlotBlock(this.slots, {this.ordinal = 0});

  final List<Slot> slots;

  /// The how-manieth run of its group this is; only a plan put together
  /// by hand has a group in two places.
  final int ordinal;

  bool get isSuperset => slots.length > 1;

  /// Stable while the block is moved or its exercises reordered.
  String get key => isSuperset
      ? 'superset.${slots.first.supersetGroup}.$ordinal'
      : 'slot.${slots.single.id}';
}

/// The day's slots in [SlotBlock]s, in order.
List<SlotBlock> slotBlocks(Routine day) {
  final blocks = <SlotBlock>[];
  final seen = <String, int>{};
  var run = <Slot>[];
  void close() {
    if (run.isEmpty) return;
    if (run.length == 1) {
      blocks.add(SlotBlock(run));
    } else {
      final group = run.first.supersetGroup!;
      final ordinal = seen[group] ?? 0;
      seen[group] = ordinal + 1;
      blocks.add(SlotBlock(run, ordinal: ordinal));
    }
    run = [];
  }

  for (final slot in day.slots) {
    final group = slot.supersetGroup;
    if (run.isNotEmpty && (group == null || group != run.first.supersetGroup)) {
      close();
    }
    run.add(slot);
    if (group == null) close();
  }
  close();
  return blocks;
}

/// Moves the block at [from] so that it ends up at block index [to]. A
/// superset moves whole and nothing lands inside one.
Routine moveBlock(Routine day, int from, int to) {
  final blocks = slotBlocks(day);
  final block = blocks.removeAt(from);
  blocks.insert(to.clamp(0, blocks.length), block);
  return day.copyWith(slots: [for (final b in blocks) ...b.slots]);
}

/// The superset [slotId] belongs to; `null` for a slot on its own.
SlotBlock? supersetOf(Routine day, String slotId) {
  for (final block in slotBlocks(day)) {
    if (block.isSuperset && block.slots.any((s) => s.id == slotId)) {
      return block;
    }
  }
  return null;
}

/// Moves an exercise of a superset to place [to] within it.
Routine moveInSuperset(Routine day, String slotId, int to) {
  final block = supersetOf(day, slotId);
  if (block == null) return day;
  final members = [...block.slots];
  final from = members.indexWhere((s) => s.id == slotId);
  members.insert(to.clamp(0, members.length - 1), members.removeAt(from));
  return _replaceBlock(day, block, members);
}

/// Every exercise of the superset of [slotId] back on its own, in place.
Routine unlinkSuperset(Routine day, String slotId) {
  final block = supersetOf(day, slotId);
  if (block == null) return day;
  return _replaceBlock(day, block, [
    for (final slot in block.slots)
      applySlotPatch(slot, {'superset': null, 'supersetRest': null}),
  ]);
}

/// Takes the superset of [slotId] out of the day, all of it.
Routine removeSuperset(Routine day, String slotId) {
  final block = supersetOf(day, slotId);
  if (block == null) return removeSlot(day, slotId);
  return _replaceBlock(day, block, const []);
}

/// Takes [slotId] out of its superset and puts it on its own right below
/// it. A superset left with one exercise is none any more.
Routine takeOutOfSuperset(Routine day, String slotId) {
  final block = supersetOf(day, slotId);
  if (block == null) return day;
  final slot = block.slots.firstWhere((s) => s.id == slotId);
  final rest = [
    for (final other in block.slots)
      if (other.id != slotId) other,
  ];
  final alone = applySlotPatch(slot, {'superset': null, 'supersetRest': null});
  return _replaceBlock(day, block, [
    if (rest.length == 1)
      applySlotPatch(rest.single, {'superset': null, 'supersetRest': null})
    else
      ...rest,
    alone,
  ]);
}

/// Adds [slot] as the last exercise of the superset of [memberId], with
/// as many rounds and the same rest as the superset has.
Routine addToSuperset(Routine day, String memberId, Slot slot) {
  final block = supersetOf(day, memberId);
  if (block == null) return addSlot(day, slot);
  final group = block.slots.first.supersetGroup;
  final joined = applySlotPatch(slot, {'superset': group});
  final rounds = setRoundCount([joined], supersetRoundCount(block.slots));
  final rested = setRoundRest(rounds, supersetRoundRest(block.slots));
  return _replaceBlock(day, block, [...block.slots, ...rested]);
}

/// Puts [members] (the same slots, changed) in place of theirs.
Routine updateSlots(Routine day, List<Slot> members) {
  final byId = {for (final slot in members) slot.id: slot};
  return day.copyWith(slots: [for (final s in day.slots) byId[s.id] ?? s]);
}

/// How many rounds a superset has: the most working sets of any of its
/// exercises (one with fewer sits the last rounds out).
int supersetRoundCount(List<Slot> members) {
  var rounds = 0;
  for (final slot in members) {
    final count = SlotSets.of(slot).working.length;
    if (count > rounds) rounds = count;
  }
  return rounds;
}

/// The rest after a round, as the workout takes it: the longest of the
/// superset's own rest and the rests of its working sets; `null` for none.
int? supersetRoundRest(List<Slot> members) {
  int? longest;
  void take(int? seconds) {
    if (seconds != null && seconds > (longest ?? 0)) longest = seconds;
  }

  for (final slot in members) {
    take(slot.supersetRestSeconds);
    for (final set in SlotSets.of(slot).working) {
      take(set.restSeconds);
    }
  }
  return longest;
}

/// Every exercise with [rounds] working sets: extra ones go, missing ones
/// repeat the exercise's last set.
List<Slot> setRoundCount(List<Slot> members, int rounds) {
  final wanted = rounds < 1 ? 1 : rounds;
  return [
    for (final slot in members)
      withSets(
        slot,
        working: [
          ...SlotSets.of(slot).working.take(wanted),
          for (var i = SlotSets.of(slot).working.length; i < wanted; i++)
            SlotSets.of(slot).working.lastOrNull ?? const PlannedSet(),
        ],
      ),
  ];
}

/// Takes round [index] (0-based) out of every exercise that has it; the
/// last round left stays.
List<Slot> removeRound(List<Slot> members, int index) {
  if (supersetRoundCount(members) <= 1) return members;
  return [
    for (final slot in members)
      SlotSets.of(slot).working.length > index &&
              SlotSets.of(slot).working.length > 1
          ? removeWorkingSet(slot, index)
          : slot,
  ];
}

/// One rest after each round: the superset's rest and the rest of every
/// working set, so the workout rests [seconds] whichever exercise ends
/// the round, and an exercise taken out keeps a sensible rest.
List<Slot> setRoundRest(List<Slot> members, int? seconds) {
  final rest = seconds == null || seconds <= 0 ? null : seconds;
  return [
    for (final slot in members)
      applySlotPatch(setRestOfAll(slot, rest), {'supersetRest': rest}),
  ];
}

Routine _replaceBlock(Routine day, SlotBlock block, List<Slot> slots) {
  final start = day.slots.indexWhere((s) => s.id == block.slots.first.id);
  final all = [...day.slots]
    ..removeRange(start, start + block.slots.length)
    ..insertAll(start, slots);
  return day.copyWith(slots: all);
}
