import 'package:collection/collection.dart';

import '../../model/program.dart';
import '../../model/routine.dart';
import '../../model/slot.dart';
import 'program_parts.dart';
import 'slot_edit.dart';

const _equality = DeepCollectionEquality();
const _setKeys = ['warmups', 'sets', 'extensions'];

/// A slot's fields in their file form, without what a week cannot change:
/// its id and the weeks it exists in.
typedef SlotFields = Map<String, Object?>;

SlotFields fieldsOf(Slot slot) => slot.toJson()
  ..remove('id')
  ..remove('weeks');

Slot slotOf(String id, SlotFields fields) =>
    Slot.fromJson({'id': id, ...fields});

/// The fields of [after] that differ from [before], by name.
Set<String> changedFields(SlotFields before, SlotFields after) => {
  for (final key in {...before.keys, ...after.keys})
    if (!_equality.equals(before[key], after[key])) key,
};

/// One day as it reads in one week: its name and its slots in order.
/// Mutable, so an edit can be laid over the weeks it reaches.
class DayState {
  DayState.of(Routine day)
    : name = day.name,
      order = [for (final slot in day.slots) slot.id],
      slots = {for (final slot in day.slots) slot.id: fieldsOf(slot)};

  String name;
  List<String> order;
  final Map<String, SlotFields> slots;

  bool has(String slotId) => slots.containsKey(slotId);

  void add(String slotId, SlotFields fields) {
    slots[slotId] = fields;
    order = [...order, slotId];
  }

  void remove(String slotId) {
    slots.remove(slotId);
    order = [
      for (final id in order)
        if (id != slotId) id,
    ];
  }

  /// Copies the fields named in [keys] from [source] onto a slot; a field
  /// the source lacks is cleared.
  ///
  /// Sets are written either in three lists or, when their kinds are mixed
  /// in another order, in one. A slot written the second way is brought to
  /// the first before one of its lists is replaced, so the others survive.
  void overlay(String slotId, SlotFields source, Iterable<String> keys) {
    final wanted = keys.toSet();
    var target = slots[slotId]!;
    var from = source;
    if (wanted.any(_setKeys.contains)) {
      target = _inThreeLists(target);
      if (_isOneList(source)) {
        from = _inThreeLists(source);
        wanted.addAll(_setKeys);
      }
    }
    slots[slotId] = {
      for (final MapEntry(:key, :value) in target.entries)
        if (!wanted.contains(key)) key: value,
      for (final key in wanted) key: ?from[key],
    };
  }

  Routine toRoutine(String id) => Routine(
    id: id,
    name: name,
    slots: [for (final slotId in order) slotOf(slotId, slots[slotId]!)],
  );
}

bool _isOneList(SlotFields fields) =>
    (fields['sets'] as List<Object?>? ?? const []).any(
      (set) => (set! as Map<String, Object?>)['type'] != null,
    );

SlotFields _inThreeLists(SlotFields fields) =>
    _isOneList(fields) ? fieldsOf(withSets(slotOf('', fields))) : fields;

/// Writes how one day reads in every week back into the program: the base
/// day holds what all weeks agree on, each week only what differs in it.
///
/// [weeks] has the day's state for every week of the program (`1` alone for
/// a program without weeks). Reading the result back with
/// `resolveProgramDay` gives exactly these states; other days are left as
/// they are. A slot that is in no week any more is gone from the program.
Program rewriteDay(Program program, String dayId, Map<int, DayState> weeks) {
  final oldDay = program.days.firstWhere((day) => day.id == dayId);
  final numbers = weeks.keys.toList()..sort();
  final presence = <String, List<int>>{};
  for (final number in numbers) {
    for (final id in weeks[number]!.order) {
      (presence[id] ??= []).add(number);
    }
  }
  final oldFields = {for (final slot in oldDay.slots) slot.id: fieldsOf(slot)};
  final baseSlots = {
    for (final MapEntry(key: id, value: present) in presence.entries)
      id: slotOf(
        id,
        _sharedFields(oldFields[id], [
          for (final number in present) weeks[number]!.slots[id]!,
        ]),
      ),
  };
  final order = _sharedOrder(oldDay, presence.keys, weeks, numbers);
  final names = {for (final number in numbers) weeks[number]!.name};
  final name = names.length == 1 ? names.single : oldDay.name;
  // The rule, the effort and the note of the day are the same in every
  // week and stay.
  final day = oldDay.copyWith(
    name: name,
    slots: [
      for (final id in order)
        slotOf(id, {
          ...fieldsOf(baseSlots[id]!),
          if (presence[id]!.length < numbers.length) 'weeks': presence[id],
        }),
    ],
  );
  final rewritten = {...oldFields.keys, ...presence.keys};
  return withPlan(
    program,
    days: [for (final old in program.days) old.id == dayId ? day : old],
    weeks: [
      for (final (index, week) in program.weeks.indexed)
        _weekOf(week, weeks[index + 1]!, day, baseSlots, rewritten),
    ],
  );
}

ProgramWeek _weekOf(
  ProgramWeek week,
  DayState state,
  Routine day,
  Map<String, Slot> baseSlots,
  Set<String> rewritten,
) {
  final natural = [
    for (final slot in day.slots)
      if (state.has(slot.id)) slot.id,
  ];
  return weekWith(
    week,
    dayNames: {
      for (final MapEntry(:key, :value) in week.dayNames.entries)
        if (key != day.id) key: value,
      if (state.name != day.name) day.id: state.name,
    },
    order: {
      for (final MapEntry(:key, :value) in week.order.entries)
        if (key != day.id) key: value,
      if (!_equality.equals(natural, state.order)) day.id: state.order,
    },
    patches: {
      for (final MapEntry(:key, :value) in week.patches.entries)
        if (!rewritten.contains(key)) key: value,
      for (final id in state.order)
        if (_patch(fieldsOf(baseSlots[id]!), state.slots[id]!) case final patch
            when patch.isNotEmpty)
          id: patch,
    },
  );
}

/// What a week has to change about the base slot to read as [wanted].
Map<String, Object?> _patch(SlotFields base, SlotFields wanted) => {
  for (final key in changedFields(base, wanted)) key: wanted[key],
};

/// The base fields of a slot: a field every week it exists in agrees on is
/// written there; one that differs between weeks keeps its old base value.
SlotFields _sharedFields(SlotFields? old, List<SlotFields> inWeeks) {
  final fields = {...?old};
  final keys = {...fields.keys, for (final week in inWeeks) ...week.keys};
  for (final key in keys) {
    final first = inWeeks.first[key];
    final isShared = inWeeks.every(
      (week) => _equality.equals(week[key], first),
    );
    if (!isShared && old != null) continue;
    if (first == null) {
      fields.remove(key);
    } else {
      fields[key] = first;
    }
  }
  return fields;
}

/// The base order of the day's slots. It follows a week's order when every
/// week can be read from that one order; otherwise the old order stays, new
/// slots at its end, and the weeks that differ carry their own.
List<String> _sharedOrder(
  Routine oldDay,
  Iterable<String> present,
  Map<int, DayState> weeks,
  List<int> numbers,
) {
  final old = [
    for (final slot in oldDay.slots)
      if (present.contains(slot.id)) slot.id,
  ];
  final kept = [
    ...old,
    for (final id in present)
      if (!old.contains(id)) id,
  ];
  bool fits(List<String> order) => numbers.every(
    (number) => _equality.equals(weeks[number]!.order, [
      for (final id in order)
        if (weeks[number]!.has(id)) id,
    ]),
  );
  if (fits(kept)) return kept;
  for (final number in numbers) {
    final order = weeks[number]!.order;
    final candidate = [
      ...order,
      for (final id in kept)
        if (!order.contains(id)) id,
    ];
    if (fits(candidate)) return candidate;
  }
  return kept;
}
