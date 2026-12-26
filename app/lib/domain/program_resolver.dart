import 'model/program.dart';
import 'model/routine.dart';
import 'model/slot.dart';
import 'model/slot_change.dart';
import 'plan/set_edits.dart';

/// The routine a program prescribes for [dayId] in week [weekNumber]
/// (1-based): the base day with that week's slots, order, names and
/// per-slot patches applied.
///
/// A program without weeks, or a week past its end, yields the base day.
Routine resolveProgramDay(Program program, int weekNumber, String dayId) {
  final day = program.days.firstWhere((d) => d.id == dayId);
  final week = weekNumber >= 1 && weekNumber <= program.weeks.length
      ? program.weeks[weekNumber - 1]
      : const ProgramWeek();

  final present = [
    for (final slot in day.slots)
      if (slot.isInWeek(weekNumber)) slot,
  ];
  final ordered = _ordered(present, week.order[dayId]);
  return Routine(
    id: day.id,
    name: week.dayNames[dayId] ?? day.name,
    progression: day.progression,
    // The day shows effort as its program says (see `tracksEffort`).
    effort: program.effort,
    note: day.note,
    slots: [
      for (final slot in ordered) applySlotPatch(slot, week.patches[slot.id]),
    ],
  );
}

/// The routine for one day of a program run: [resolveProgramDay] with the
/// lifter's own [changes] on top. For each slot the latest change that
/// started on or before this day applies.
Routine resolveRunDay(
  Program program,
  List<SlotChange> changes, {
  required int cycle,
  required int weekNumber,
  required String dayId,
}) {
  final day = resolveProgramDay(program, weekNumber, dayId);
  if (changes.isEmpty) return day;
  final active = _activeChanges(
    program,
    changes,
    cycle: cycle,
    weekNumber: weekNumber,
    dayId: dayId,
  );
  return day.copyWith(
    slots: [
      for (final slot in day.slots)
        applySlotPatch(slot, active[slot.id]?.patch),
    ],
  );
}

/// The lifter's change in force for [slotId] on this day of the run (the
/// latest one that started on or before it), if any.
SlotChange? activeSlotChange(
  Program program,
  List<SlotChange> changes, {
  required String slotId,
  required int cycle,
  required int weekNumber,
  required String dayId,
}) => _activeChanges(
  program,
  changes,
  cycle: cycle,
  weekNumber: weekNumber,
  dayId: dayId,
)[slotId];

Map<String, SlotChange> _activeChanges(
  Program program,
  List<SlotChange> changes, {
  required int cycle,
  required int weekNumber,
  required String dayId,
}) {
  final dayIndex = {
    for (final (index, day) in program.days.indexed) day.id: index,
  };
  List<int> rank(int cycle, int week, String dayId) => [
    cycle,
    week,
    dayIndex[dayId] ?? 0,
  ];
  final now = rank(cycle, weekNumber, dayId);
  final active = <String, SlotChange>{};
  for (final change in changes) {
    final from = rank(change.cycle, change.weekNumber, change.dayId);
    if (_compareRanks(from, now) > 0) continue;
    final current = active[change.slotId];
    if (current == null || !_isBefore(change, current, rank)) {
      active[change.slotId] = change;
    }
  }
  return active;
}

bool _isBefore(
  SlotChange a,
  SlotChange b,
  List<int> Function(int, int, String) rank,
) {
  final byPosition = _compareRanks(
    rank(a.cycle, a.weekNumber, a.dayId),
    rank(b.cycle, b.weekNumber, b.dayId),
  );
  if (byPosition != 0) return byPosition < 0;
  final aAt = a.changedAt, bAt = b.changedAt;
  return aAt != null && bAt != null && aAt.isBefore(bAt);
}

int _compareRanks(List<int> a, List<int> b) {
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return a[i].compareTo(b[i]);
  }
  return 0;
}

/// Applies a JSON merge patch of slot fields; `null` values remove a field.
/// The slot's identity and week membership cannot be patched. Set edits
/// under [setEditsKey] are laid over the slot's own sets afterwards (see
/// `applySetEdits`), so one patch fits weeks that plan different sets.
Slot applySlotPatch(Slot slot, Map<String, Object?>? patch) {
  if (patch == null || patch.isEmpty) return slot;
  final json = slot.toJson();
  for (final entry in patch.entries) {
    if (const {'id', 'weeks', setEditsKey}.contains(entry.key)) continue;
    if (entry.value == null) {
      json.remove(entry.key);
    } else {
      json[entry.key] = entry.value;
    }
  }
  final patched = Slot.fromJson(json);
  final edits = patch[setEditsKey];
  return edits is List<Object?> ? applySetEdits(patched, edits) : patched;
}

List<Slot> _ordered(List<Slot> slots, List<String>? order) {
  if (order == null) return slots;
  final rank = {for (var i = 0; i < order.length; i++) order[i]: i};
  final indexed = slots.indexed.toList()
    ..sort((a, b) {
      final byRank = (rank[a.$2.id] ?? order.length).compareTo(
        rank[b.$2.id] ?? order.length,
      );
      return byRank != 0 ? byRank : a.$1.compareTo(b.$1);
    });
  return [for (final entry in indexed) entry.$2];
}
