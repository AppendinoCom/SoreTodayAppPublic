import 'package:collection/collection.dart';

import '../../model/program.dart';
import '../../model/routine.dart';
import '../../model/slot.dart';
import '../edit/day_weeks.dart';
import '../edit/program_edit.dart';
import '../edit/program_parts.dart';
import 'former_ids.dart';
import 'update_selection.dart';

const _equality = DeepCollectionEquality();

/// Brings the changes from [base] to [theirs] into [mine], the lifter's
/// edited copy of [base]. Whatever the lifter changed stays as they have
/// it, down to one value of one set in one week; everything they left
/// alone reads as [theirs].
///
/// Exercises merge one by one. One in another's place stays and takes the
/// new sets, one the lifter took out stays out, and one that is new in
/// [theirs] comes in. An exercise [theirs] does not have at all stays, too,
/// even when [base] had it: a program that came from a file may hold
/// exercises the lifter had added there. Only the [dropped] ones go, which
/// the program itself had. [selection] is what the lifter wants otherwise.
///
/// `null` when the two cannot be laid over each other, so somebody has to
/// choose: one of them runs over another number of weeks, or the new
/// version is built of other days.
Program? mergeProgram({
  required Program mine,
  required Program base,
  required Program theirs,
  Set<String> dropped = const {},
  UpdateSelection selection = const UpdateSelection(),
}) {
  final hasOneFrame =
      mine.weeks.length == base.weeks.length &&
      _equality.equals(_frameOf(base), _frameOf(theirs));
  return hasOneFrame
      ? _ProgramMerge(mine, base, theirs, dropped, selection).run()
      : null;
}

/// What two versions have to share to be laid over each other.
Object _frameOf(Program program) => [
  program.weeks.length,
  {for (final day in program.days) day.id},
];

/// The lifter's value where they changed it, the new one where not.
T _pick<T>(T mine, T base, T theirs) =>
    _equality.equals(mine, base) ? theirs : mine;

class _ProgramMerge {
  _ProgramMerge(
    this.mine,
    this.base,
    this.theirs,
    this.dropped,
    this.selection,
  );

  final Program mine;
  final Program base;
  final Program theirs;
  final Set<String> dropped;
  final UpdateSelection selection;

  Program run() {
    var program = theirs;
    for (final day in base.days) {
      if (_dayOf(mine, day.id) == null) program = removeDay(program, day.id);
    }
    for (final day in mine.days) {
      if (_dayOf(base, day.id) == null) {
        program = withPlan(program, days: [...program.days, day]);
        program = rewriteDay(program, day.id, dayStates(mine, day.id));
      } else if (_isEdited(day.id) || _isChosen(day.id)) {
        program = _mergeDay(program, day);
      }
    }
    return _withTexts(program);
  }

  static Routine? _dayOf(Program program, String id) =>
      program.days.where((day) => day.id == id).firstOrNull;

  bool _isEdited(String dayId) {
    Object read(Program program) {
      final day = _dayOf(program, dayId)!;
      return [
        day.copyWith(slots: const []).toJson(),
        for (final state in dayStates(program, dayId).values)
          [state.name, state.order, state.slots],
      ];
    }

    return !_equality.equals(read(mine), read(base));
  }

  /// Whether the day has exercises that are not the program's, or some the
  /// lifter leaves as they are.
  bool _isChosen(String dayId) {
    final known = {..._slotIdsOf(theirs, dayId), ...dropped};
    final old = _slotIdsOf(base, dayId);
    return known.any(selection.left.contains) || !known.containsAll(old);
  }

  static Set<String> _slotIdsOf(Program program, String dayId) => {
    for (final slot in _dayOf(program, dayId)!.slots) slot.id,
  };

  Program _mergeDay(Program program, Routine day) {
    final own = dayStates(mine, day.id);
    final old = dayStates(base, day.id);
    final fresh = dayStates(theirs, day.id);
    final known = {..._slotIdsOf(theirs, day.id), ...dropped};
    final merged = rewriteDay(program, day.id, {
      for (final MapEntry(key: week, value: state) in own.entries)
        week: _mergeWeek(state, old[week]!, fresh[week]!, known: known),
    });
    final before = _dayOf(base, day.id)!;
    return withPlan(
      merged,
      days: [
        for (final each in merged.days)
          each.id == day.id
              ? Routine(
                  id: each.id,
                  name: each.name,
                  slots: each.slots,
                  progression: _pick(
                    day.progression,
                    before.progression,
                    each.progression,
                  ),
                  effort: _pick(day.effort, before.effort, each.effort),
                  note: _pick(day.note, before.note, each.note),
                  origin: each.origin,
                )
              : each,
      ],
    );
  }

  /// One week of a day whose slots [known] are the program's, now or in an
  /// earlier version, in any week.
  DayState _mergeWeek(
    DayState own,
    DayState old,
    DayState fresh, {
    required Set<String> known,
  }) {
    final left = selection.left;
    bool stays(String id) {
      if (!known.contains(id)) return !selection.removed.contains(id);
      // What the lifter put into this week is theirs; what they did not is
      // here as long as the new version plans it.
      return left.contains(id) || !old.has(id) || fresh.has(id);
    }

    final slots = {
      for (final id in own.order)
        if (stays(id))
          id: switch ((old.slots[id], fresh.slots[id])) {
            (final before?, final after?) when !left.contains(id) => _mergeSlot(
              own.slots[id]!,
              before,
              after,
            ),
            _ => own.slots[id]!,
          },
      // One the old version had here was taken out by the lifter.
      for (final id in fresh.order)
        if (!own.has(id) && !old.has(id) && !left.contains(id))
          id: fresh.slots[id]!,
    };
    final order = _orderOf(own, old, fresh, slots);
    own.slots
      ..clear()
      ..addAll(slots);
    return own
      ..name = _pick(own.name, old.name, fresh.name)
      ..order = order;
  }

  /// The order of the week's merged [slots]: the lifter's where they moved
  /// an exercise, the new version's where not. What only the other one has
  /// comes after the exercise it stood behind there.
  List<String> _orderOf(
    DayState own,
    DayState old,
    DayState fresh,
    Map<String, SlotFields> slots,
  ) {
    final isReordered = !_equality.equals(
      [
        for (final id in own.order)
          if (old.has(id)) id,
      ],
      [
        for (final id in old.order)
          if (own.has(id)) id,
      ],
    );
    if (isReordered) return _woven(own.order, fresh.order, slots);
    return _woven(
      [
        for (final id in fresh.order)
          if (!selection.left.contains(id)) id,
      ],
      own.order,
      slots,
    );
  }

  Program _withTexts(Program program) {
    final order = [for (final day in mine.days) day.id];
    final isReordered = !_equality.equals(order, [
      for (final day in base.days)
        if (order.contains(day.id)) day.id,
      for (final id in order)
        if (_dayOf(base, id) == null) id,
    ]);
    return Program(
      id: mine.id,
      name: _pick(mine.name, base.name, theirs.name),
      version: theirs.version,
      shortDescription: _pick(
        mine.shortDescription,
        base.shortDescription,
        theirs.shortDescription,
      ),
      description: _pick(
        mine.description,
        base.description,
        theirs.description,
      ),
      techniques: _techniques(),
      exercises: theirs.exercises,
      days: isReordered
          ? [for (final id in order) _dayOf(program, id)!]
          : program.days,
      weeks: [
        for (final (index, week) in program.weeks.indexed)
          _mergeWeekTexts(week, mine.weeks[index], base.weeks[index]),
      ],
      schedule: _isSameSchedule ? program.schedule : mine.schedule,
      effort: _pick(mine.effort, base.effort, theirs.effort),
    );
  }

  bool get _isSameSchedule => _equality.equals(
    [for (final entry in mine.schedule) entry.toJson()],
    [for (final entry in base.schedule) entry.toJson()],
  );

  static ProgramWeek _mergeWeekTexts(
    ProgramWeek week,
    ProgramWeek own,
    ProgramWeek old,
  ) => weekWith(
    week,
    label: Changed(_pick(own.label, old.label, week.label)),
    note: Changed(_pick(own.note, old.note, week.note)),
    kind: Changed(_pick(own.chosenKind, old.chosenKind, week.chosenKind)),
  );

  /// Every technique of the new version and the lifter's own ones; a slot
  /// may name either.
  List<Technique> _techniques() {
    final own = {for (final each in mine.techniques) each.id: each};
    final old = {for (final each in base.techniques) each.id: each};
    final fresh = {for (final each in theirs.techniques) each.id: each};
    return [
      for (final technique in theirs.techniques)
        if (own[technique.id] case final kept?
            when !_equality.equals(kept.toJson(), old[technique.id]?.toJson()))
          kept
        else
          technique,
      for (final technique in mine.techniques)
        if (!fresh.containsKey(technique.id)) technique,
    ];
  }
}

/// The [slots] in the order of [lead], each one only [rest] has behind the
/// slot it follows there. It never comes between two exercises of one
/// superset.
List<String> _woven(
  List<String> lead,
  List<String> rest,
  Map<String, SlotFields> slots,
) {
  final order = [
    for (final id in lead)
      if (slots.containsKey(id)) id,
  ];
  Object? groupAt(int index) =>
      index < order.length ? slots[order[index]]!['superset'] : null;
  String? previous;
  for (final id in rest.where(slots.containsKey)) {
    if (!order.contains(id)) {
      var at = previous == null ? 0 : order.indexOf(previous) + 1;
      final own = slots[id]!['superset'];
      while (at > 0 &&
          groupAt(at) != null &&
          groupAt(at) != own &&
          groupAt(at) == groupAt(at - 1)) {
        at++;
      }
      order.insert(at, id);
    }
    previous = id;
  }
  return order;
}

const _setKeys = {'warmups', 'sets', 'extensions'};

/// What a slot says about its exercise; another exercise in its place has
/// nothing to do with it.
const _exerciseKeys = {'note', 'subs', 'percentOf'};

SlotFields _mergeSlot(SlotFields own, SlotFields old, SlotFields fresh) {
  final isSwapped = own['exercise'] != old['exercise'];
  final fields = {
    for (final key in {...own.keys, ...fresh.keys})
      if (!_setKeys.contains(key))
        key: ?(isSwapped && _exerciseKeys.contains(key)
            ? own[key]
            : _pick(own[key], old[key], fresh[key])),
  };
  final sets = _mergeSets(_setsOf(own), _setsOf(old), _setsOf(fresh));
  return {
    ...fields,
    // Written by the slot itself, so equal sets are written the same way.
    for (final MapEntry(:key, :value) in fieldsOf(
      Slot.fromJson({'id': '', 'exercise': '', 'sets': sets}),
    ).entries)
      if (_setKeys.contains(key)) key: value,
  };
}

typedef _SetFields = Map<String, Object?>;

List<_SetFields> _setsOf(SlotFields fields) => [
  for (final set in slotOf('', fields).sets) set.toJson(),
];

/// Set by set and value by value while all three have the same sets; once
/// the lifter added or took one out, the sets are theirs.
List<_SetFields> _mergeSets(
  List<_SetFields> own,
  List<_SetFields> old,
  List<_SetFields> fresh,
) {
  if (_equality.equals(own, old)) return fresh;
  Object kinds(List<_SetFields> sets) => [for (final set in sets) set['type']];
  final areAlike =
      _equality.equals(kinds(own), kinds(old)) &&
      _equality.equals(kinds(old), kinds(fresh));
  if (!areAlike) return own;
  return [
    for (final (index, set) in own.indexed)
      {
        for (final key in {...set.keys, ...fresh[index].keys})
          key: ?_pick(set[key], old[index][key], fresh[index][key]),
      },
  ];
}
