import 'package:collection/collection.dart';

import '../../model/exercise.dart';
import '../../model/planned_set.dart';
import '../../model/routine.dart';
import '../../model/slot.dart';
import '../edit/program_parts.dart';
import 'run_plan.dart';

const _equality = DeepCollectionEquality();

/// What of a planned exercise reads differently, in the order it is told.
enum PlanChangeField {
  added,
  removed,
  exercise,

  /// The reps and the effort of every working set.
  reps,
  effort,

  /// The percentage of the one-rep max of every working set.
  percent,
  warmups,
  rest,

  /// The technique after the last set, or the sets it is made of.
  technique,
  substitutions,
  note,

  /// The place in the day, the superset and how a set is logged.
  other,
}

/// One thing that reads differently after a program changed, with every
/// week it is so in.
class PlanChange {
  const PlanChange({
    required this.field,
    required this.dayName,
    required this.slotId,
    required this.exercise,
    required this.weeks,
    this.from = const [],
    this.to = const [],
  });

  final PlanChangeField field;
  final String dayName;
  final String slotId;

  /// The exercise by name, as trained before the change, in the last week
  /// the slot is in: a swap holds from its week on. An added one as planned
  /// now.
  final String exercise;

  /// The weeks from 1, in order; `1` alone in a program without weeks.
  final List<int> weeks;

  /// What it said and says now: one value per working set for reps and
  /// percent (a label) and effort (a RIR), `null` for a set without a target; the
  /// number of the warm-ups; the names of the substitutions; one text for
  /// anything else, none where there is nothing to say.
  final List<Object?> from;
  final List<Object?> to;
}

/// Everything of the planned exercises that reads differently in [after]
/// than in [before], in the order of the plan and with the lifter's swaps
/// on both. Weeks only one of them has are not compared.
///
/// [exercises] are the exercises as the app has them before, and
/// [exercisesAfter] as it has them then: their notes and substitutions hold
/// where a slot has none of its own. An exercise goes by its new name; one
/// that is only renamed is no other exercise.
List<PlanChange> planChanges(
  RunPlan before,
  RunPlan after, {
  required Map<String, Exercise> exercises,
  required Map<String, Exercise> exercisesAfter,
}) {
  final comparison = _PlanComparison(exercises, exercisesAfter);
  final weeks = [weekCountOf(before.program), weekCountOf(after.program)].min;
  for (final dayId in {
    for (final day in after.program.days) day.id,
    for (final day in before.program.days) day.id,
  }) {
    for (var week = 1; week <= weeks; week++) {
      comparison.compareDay(
        week,
        before.day(week, dayId),
        after.day(week, dayId),
      );
    }
  }
  return comparison.changes;
}

class _PlanComparison {
  _PlanComparison(this.exercises, this.exercisesAfter);

  final Map<String, Exercise> exercises;
  final Map<String, Exercise> exercisesAfter;
  final _found = <PlanChange>[];

  /// What each slot trains in the last week compared so far.
  final _exerciseOf = <String, String>{};

  /// By exercise in the order they were met, each field by itself.
  List<PlanChange> get changes {
    final slots = <String>[];
    for (final change in _found) {
      if (!slots.contains(change.slotId)) slots.add(change.slotId);
    }
    return [
      for (final change in _found)
        PlanChange(
          field: change.field,
          dayName: change.dayName,
          slotId: change.slotId,
          exercise: _exerciseOf[change.slotId]!,
          weeks: change.weeks,
          from: change.from,
          to: change.to,
        ),
    ].sortedByCompare(
      (change) => (slots.indexOf(change.slotId), change.field.index),
      (a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2,
    );
  }

  void compareDay(int week, Routine? before, Routine? after) {
    final old = {
      for (final slot in before?.slots ?? const <Slot>[]) slot.id: slot,
    };
    final fresh = {
      for (final slot in after?.slots ?? const <Slot>[]) slot.id: slot,
    };
    for (final slot in [...fresh.values, ...old.values]) {
      _exerciseOf[slot.id] = _nameOf(slot.exerciseId);
    }
    final dayName = (after ?? before)!.name;
    for (final MapEntry(key: id, value: slot) in fresh.entries) {
      final was = old[id];
      if (was == null) {
        _add(PlanChangeField.added, week, dayName, slot);
      } else {
        _compareSlot(week, dayName, was, slot);
      }
    }
    for (final MapEntry(key: id, value: slot) in old.entries) {
      if (!fresh.containsKey(id)) {
        _add(PlanChangeField.removed, week, dayName, slot);
      }
    }
    final stayed = [
      for (final id in old.keys)
        if (fresh.containsKey(id)) id,
    ];
    final now = [
      for (final id in fresh.keys)
        if (old.containsKey(id)) id,
    ];
    for (final (index, id) in now.indexed) {
      if (stayed[index] != id) {
        _add(PlanChangeField.other, week, dayName, old[id]!);
      }
    }
  }

  void _compareSlot(int week, String dayName, Slot old, Slot fresh) {
    void compare(PlanChangeField field, Object? from, Object? to) {
      if (_equality.equals(from, to)) return;
      _add(
        field,
        week,
        dayName,
        old,
        from: from is List<Object?> ? from : [?from],
        to: to is List<Object?> ? to : [?to],
      );
    }

    compare(
      PlanChangeField.exercise,
      _nameOf(old.exerciseId),
      _nameOf(fresh.exerciseId),
    );
    compare(PlanChangeField.reps, _repsOf(old), _repsOf(fresh));
    compare(PlanChangeField.effort, _effortOf(old), _effortOf(fresh));
    compare(PlanChangeField.percent, _percentOf(old), _percentOf(fresh));
    compare(
      PlanChangeField.substitutions,
      _substitutesOf(old, exercises),
      _substitutesOf(fresh, exercisesAfter),
    );
    compare(
      PlanChangeField.note,
      _noteOf(old, exercises),
      _noteOf(fresh, exercisesAfter),
    );
    if (!_equality.equals(_warmupsOf(old), _warmupsOf(fresh))) {
      _add(
        PlanChangeField.warmups,
        week,
        dayName,
        old,
        from: [_warmupsOf(old).length],
        to: [_warmupsOf(fresh).length],
      );
    }
    if (!_equality.equals(_restOf(old), _restOf(fresh))) {
      _add(
        PlanChangeField.rest,
        week,
        dayName,
        old,
        from: [?old.restNote],
        to: [?fresh.restNote],
      );
    }
    if (!_equality.equals(_techniqueOf(old), _techniqueOf(fresh))) {
      _add(PlanChangeField.technique, week, dayName, old);
    }
    if (!_equality.equals(_otherOf(old), _otherOf(fresh))) {
      _add(PlanChangeField.other, week, dayName, old);
    }
  }

  /// Adds the change, or its week to the same change of another week.
  void _add(
    PlanChangeField field,
    int week,
    String dayName,
    Slot slot, {
    List<Object?> from = const [],
    List<Object?> to = const [],
  }) {
    for (final change in _found) {
      if (change.field == field &&
          change.slotId == slot.id &&
          _equality.equals(change.from, from) &&
          _equality.equals(change.to, to)) {
        if (!change.weeks.contains(week)) change.weeks.add(week);
        return;
      }
    }
    _found.add(
      PlanChange(
        field: field,
        dayName: dayName,
        slotId: slot.id,
        exercise: _nameOf(slot.exerciseId),
        weeks: [week],
        from: from,
        to: to,
      ),
    );
  }

  String _nameOf(String exerciseId) =>
      (exercisesAfter[exerciseId] ?? exercises[exerciseId])?.name.trim() ??
      exerciseId;

  List<String> _substitutesOf(Slot slot, Map<String, Exercise> known) => [
    for (final id
        in slot.substitutionIds ??
            known[slot.exerciseId]?.substitutionIds ??
            const <String>[])
      _nameOf(id),
  ];
}

String _noteOf(Slot slot, Map<String, Exercise> known) =>
    (slot.note ?? known[slot.exerciseId]?.note ?? '').trim();

Iterable<PlannedSet> _setsOf(Slot slot, SetType type) =>
    slot.sets.where((set) => set.type == type);

List<Object?> _repsOf(Slot slot) =>
    _said([for (final set in _setsOf(slot, SetType.working)) set.reps?.label]);

List<Object?> _effortOf(Slot slot) =>
    _said([for (final set in _setsOf(slot, SetType.working)) set.rir]);

List<Object?> _percentOf(Slot slot) => _said([
  for (final set in _setsOf(slot, SetType.working)) set.percent?.label,
]);

/// Nothing where no set has a value: a slot without percentages says the
/// same about them however many sets it has.
List<Object?> _said(List<Object?> values) =>
    values.every((value) => value == null) ? const [] : values;

List<Object?> _warmupsOf(Slot slot) => [
  for (final set in _setsOf(slot, SetType.warmup)) set.toJson(),
];

Object _restOf(Slot slot) {
  final ofSets = {
    for (final set in _setsOf(slot, SetType.working)) set.restSeconds,
  };
  return [
    slot.restNote,
    slot.supersetRestSeconds,
    // One rest for all sets is the same however many sets there are.
    if (ofSets.length == 1)
      ofSets.single
    else
      for (final set in _setsOf(slot, SetType.working)) set.restSeconds,
  ];
}

Object _techniqueOf(Slot slot) => [
  slot.techniqueId,
  for (final set in slot.sets)
    if (set.type != SetType.warmup && set.type != SetType.working) set.toJson(),
];

/// The rest of what a slot says, without what the fields above tell.
Object _otherOf(Slot slot) => [
  slot.inputMode,
  slot.supersetGroup,
  slot.progression,
  slot.choices?.toJson(),
  slot.percentOf,
  for (final set in _setsOf(slot, SetType.working))
    if ({...set.toJson()}..removeWhere((key, _) => _told.contains(key))
        case final more when more.isNotEmpty)
      more,
];

/// What of a working set the other fields tell.
const _told = {'reps', 'rir', 'percent', 'rest'};
