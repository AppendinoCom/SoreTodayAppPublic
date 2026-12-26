import 'package:collection/collection.dart';

import '../../model/program.dart';
import '../../model/routine.dart';
import '../../model/slot_change.dart';
import '../../program_resolver.dart';
import 'day_weeks.dart';
import 'edit_reach.dart';
import 'program_parts.dart';

/// A program and the lifter's swaps on it, after an edit.
class EditedPlan {
  const EditedPlan(this.program, this.changes);

  final Program program;
  final List<SlotChange> changes;
}

/// Saves an edited day into the program, for the weeks [reach] names.
///
/// [draft] is the day of [week] as the lifter left it in the editor. It
/// started as the day the run shows (`resolveRunDay`), swaps included, so
/// what changed is the difference between the two: the name, the order,
/// slots added and taken out, and per slot the fields that are not the
/// same any more. Only that difference is written, into every week of the
/// reach; a field the lifter did not touch keeps what each week says.
///
/// The rules about weeks, cycles and swaps are at [EditReach].
EditedPlan applyDayEdit({
  required Program program,
  required int week,
  required String dayId,
  required Routine draft,
  required EditReach reach,
  List<SlotChange> changes = const [],
  int cycle = 1,
}) {
  final weekCount = weekCountOf(program);
  final numbers = [for (var number = 1; number <= weekCount; number++) number];
  final reached = program.weeks.isEmpty
      ? {1}
      : weeksInReach(reach, week: week, weekCount: weekCount);
  Routine shown(int number) => resolveRunDay(
    program,
    changes,
    cycle: cycle,
    weekNumber: number,
    dayId: dayId,
  );
  final edit = _DayDifference(shown(week), draft);
  final swapped = _swappedFields(changes);
  final taken = {
    for (final MapEntry(key: id, value: fields) in edit.fields.entries)
      if (fields.intersection(swapped[id] ?? const {}) case final both
          when both.isNotEmpty)
        id: both,
  };
  final weeks = {
    for (final number in numbers)
      number: DayState.of(resolveProgramDay(program, number, dayId)),
  };
  for (final number in numbers) {
    final state = weeks[number]!;
    if (reached.contains(number)) {
      edit.applyTo(state);
    } else if (taken.isNotEmpty) {
      // A swap is about to let go of these fields; the weeks outside the
      // reach keep showing what it made them show.
      final run = DayState.of(shown(number));
      for (final MapEntry(key: id, value: fields) in taken.entries) {
        if (state.has(id)) state.overlay(id, run.slots[id]!, fields);
      }
    }
  }
  final rewritten = rewriteDay(program, dayId, weeks);
  // The rule of a day is the same in every week: it is not part of the
  // reach.
  final edited = withPlan(
    rewritten,
    days: [
      for (final day in rewritten.days)
        day.id == dayId ? day.copyWith(progression: draft.progression) : day,
    ],
  );
  final left = {
    for (final day in edited.days)
      for (final slot in day.slots) slot.id,
  };
  return EditedPlan(edited, [
    for (final change in changes)
      if (left.contains(change.slotId)) _without(change, taken[change.slotId]),
  ]);
}

/// Per slot, the fields any of the lifter's swaps sets.
Map<String, Set<String>> _swappedFields(List<SlotChange> changes) {
  final fields = <String, Set<String>>{};
  for (final change in changes) {
    (fields[change.slotId] ??= {}).addAll(change.patch?.keys ?? const []);
  }
  return fields;
}

SlotChange _without(SlotChange change, Set<String>? fields) {
  final patch = change.patch;
  if (fields == null || patch == null) return change;
  return SlotChange(
    slotId: change.slotId,
    cycle: change.cycle,
    weekNumber: change.weekNumber,
    dayId: change.dayId,
    changedAt: change.changedAt,
    patch: {
      for (final MapEntry(:key, :value) in patch.entries)
        if (!fields.contains(key)) key: value,
    },
  );
}

/// What the lifter changed about a day: [before] is what the editor showed
/// when it opened, [after] what it shows now.
class _DayDifference {
  _DayDifference(Routine before, Routine after)
    : _after = DayState.of(after),
      name = before.name == after.name ? null : after.name {
    final old = DayState.of(before);
    removed = {
      for (final id in old.order)
        if (!_after.has(id)) id,
    };
    added = [
      for (final id in _after.order)
        if (!old.has(id)) id,
    ];
    fields = {
      for (final id in _after.order)
        if (old.has(id))
          if (changedFields(old.slots[id]!, _after.slots[id]!) case final keys
              when keys.isNotEmpty)
            id: keys,
    };
    final survivors = [
      for (final id in old.order)
        if (_after.has(id)) id,
    ];
    isReordered = !const ListEquality<String>().equals(_after.order, [
      ...survivors,
      ...added,
    ]);
  }

  final DayState _after;

  /// The new name, or `null` when it was left alone.
  final String? name;
  late final Set<String> removed;
  late final List<String> added;

  /// Per slot that was there before, the fields that differ now.
  late final Map<String, Set<String>> fields;

  /// The slots stand in another order than taking out and adding at the
  /// end would give.
  late final bool isReordered;

  /// Lays the difference over the day of one week. A slot that is not in
  /// that week is not brought into it; slots only that week has keep their
  /// order behind the ones the lifter arranged.
  void applyTo(DayState week) {
    if (name != null) week.name = name!;
    removed.forEach(week.remove);
    for (final MapEntry(key: id, value: keys) in fields.entries) {
      if (week.has(id)) week.overlay(id, _after.slots[id]!, keys);
    }
    for (final id in added) {
      week.add(id, _after.slots[id]!);
    }
    if (!isReordered) return;
    week.order = [
      for (final id in _after.order)
        if (week.has(id)) id,
      for (final id in week.order)
        if (!_after.has(id)) id,
    ];
  }
}
