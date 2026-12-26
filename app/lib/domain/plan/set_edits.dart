import 'dart:math' as math;

import 'package:collection/collection.dart';

import '../model/planned_set.dart';
import '../model/slot.dart';

/// The slot-patch key holding [SetEdit]s: changes to a slot's sets that
/// each week of a program lays over its own planned sets, instead of
/// replacing them with one week's list (see `applySlotPatch`).
const setEditsKey = 'setEdits';

/// The slot fields that hold sets, which a lasting patch never replaces
/// whole: it says what changed in them as [setEditsKey] instead.
const setFieldKeys = {'warmups', 'sets', 'extensions'};

const _equality = DeepCollectionEquality();

/// Which sets of a slot a set edit is about: `warmup`, `working`, or the
/// type of an intensity set (`drop`, `myoRep`...). Each edit counts the
/// sets of its kind only, so warm-ups added in one week do not shift
/// which working set an edit is about.
String _kindOf(PlannedSet set) => set.type.name;

/// The edits that turn the sets of [before] into those of [after], in the
/// form each week can lay over its own sets (see [applySetEdits]):
///
/// - `{"op": "set", "kind", "index", "field", "from", "to"}`: one field of
///   one set changed;
/// - `{"op": "add", "kind", "set", "copiesLast"}`: a set was added; when
///   it is a copy of the last one of its kind ([copiesLast]), each week
///   copies its own last one;
/// - `{"op": "remove", "kind"}`: the last set of the kind was taken away.
List<Map<String, Object?>> setEditsBetween(Slot before, Slot after) {
  final from = _byKind(before.sets), to = _byKind(after.sets);
  final edits = <Map<String, Object?>>[];
  for (final kind in {...from.keys, ...to.keys}) {
    final a = from[kind] ?? const <PlannedSet>[];
    final b = to[kind] ?? const <PlannedSet>[];
    final common = math.min(a.length, b.length);
    for (var index = 0; index < common; index++) {
      edits.addAll(_fieldEdits(kind, index, a[index], b[index]));
    }
    for (var index = common; index < b.length; index++) {
      final previous = index > 0 ? b[index - 1] : a.lastOrNull;
      final set = b[index].toJson();
      edits.add({
        'op': 'add',
        'kind': kind,
        'set': set,
        'copiesLast':
            previous != null && _equality.equals(previous.toJson(), set),
      });
    }
    for (var index = common; index < a.length; index++) {
      edits.add({'op': 'remove', 'kind': kind});
    }
  }
  return edits;
}

Iterable<Map<String, Object?>> _fieldEdits(
  String kind,
  int index,
  PlannedSet before,
  PlannedSet after,
) sync* {
  final a = before.toJson(), b = after.toJson();
  for (final field in {...a.keys, ...b.keys}) {
    if (field == 'type' || _equality.equals(a[field], b[field])) continue;
    yield {
      'op': 'set',
      'kind': kind,
      'index': index,
      'field': field,
      'from': a[field],
      'to': b[field],
    };
  }
}

Map<String, List<PlannedSet>> _byKind(List<PlannedSet> sets) {
  final kinds = <String, List<PlannedSet>>{};
  for (final set in sets) {
    (kinds[_kindOf(set)] ??= []).add(set);
  }
  return kinds;
}

/// [slot] with [edits] (from [setEditsBetween]) laid over its own sets.
///
/// The rule that keeps a program's weeks their own:
/// - a RIR target that changed moves by the same step in every week
///   (RIR 2 to 1 makes a week planned at RIR 3 aim for 2, never below 0);
///   one turned off is off everywhere, one turned on is set where a week
///   has none;
/// - any other field takes the new value only where the week planned the
///   same value as the day it was changed on; a week that planned
///   something else (its own reps, its own rest) keeps it;
/// - an added set copies the week's own last set of its kind when the
///   lifter copied theirs, else it is added as the lifter made it;
/// - a removed set takes away the week's last set of its kind.
///
/// Edits about a set the week does not have are left out.
Slot applySetEdits(Slot slot, List<Object?> edits) {
  var sets = [...slot.sets];
  for (final edit in edits.whereType<Map<String, Object?>>()) {
    sets = switch (edit['op']) {
      'set' => _setField(sets, edit),
      'add' => _add(sets, edit),
      'remove' => _remove(sets, edit['kind']),
      _ => sets,
    };
  }
  final json = slot.toJson()
    ..removeWhere((key, _) => setFieldKeys.contains(key));
  return Slot.fromJson({
    ...json,
    'sets': [
      for (final set in sets) {...set.toJson(), 'type': set.type.name},
    ],
  });
}

List<int> _positionsOf(List<PlannedSet> sets, Object? kind) => [
  for (final (index, set) in sets.indexed)
    if (_kindOf(set) == kind) index,
];

List<PlannedSet> _setField(List<PlannedSet> sets, Map<String, Object?> edit) {
  final positions = _positionsOf(sets, edit['kind']);
  final index = edit['index'];
  final field = edit['field'];
  if (index is! int || index >= positions.length || field is! String) {
    return sets;
  }
  final at = positions[index];
  final json = sets[at].toJson();
  final value = _fieldValue(field, json[field], edit['from'], edit['to']);
  if (_equality.equals(value, json[field])) return sets;
  if (value == null) {
    json.remove(field);
  } else {
    json[field] = value;
  }
  return [...sets]..[at] = PlannedSet.fromJson(json);
}

Object? _fieldValue(String field, Object? value, Object? from, Object? to) {
  if (field != 'rir') return _equality.equals(value, from) ? to : value;
  if (to == null) return null;
  if (from == null || value == null) return value ?? to;
  if (value is! num || from is! num || to is! num) return value;
  return math.max(0, value + (to - from));
}

List<PlannedSet> _add(List<PlannedSet> sets, Map<String, Object?> edit) {
  final kind = edit['kind'];
  final given = edit['set'];
  final positions = _positionsOf(sets, kind);
  final PlannedSet set;
  if (positions.isNotEmpty && edit['copiesLast'] == true) {
    set = sets[positions.last];
  } else if (given is Map<String, Object?>) {
    set = PlannedSet.fromJson({...given, 'type': kind});
  } else {
    return sets;
  }
  final at = positions.isNotEmpty
      ? positions.last + 1
      : switch (kind) {
          'warmup' => 0,
          'working' => _positionsOf(sets, 'warmup').length,
          _ => sets.length,
        };
  return [...sets]..insert(at, set);
}

List<PlannedSet> _remove(List<PlannedSet> sets, Object? kind) {
  final positions = _positionsOf(sets, kind);
  if (positions.isEmpty) return sets;
  return [...sets]..removeAt(positions.last);
}
