import 'package:collection/collection.dart';

import '../../model/exercise.dart';
import '../../model/program.dart';
import '../../model/slot_change.dart';

const _equality = DeepCollectionEquality();

/// [program] reading as its own file says once it is stored next to
/// exercises the app already knows.
///
/// The app keeps one exercise per id and never overwrites it, so an
/// exercise two programs share, or one from an older version, may carry
/// another note or other substitutions than [program] gives it. Where it
/// does, the slot that relies on them says them itself.
///
/// [known] are the exercises the app has; the program's own are in it.
Program withPinnedDefaults(Program program, Map<String, Exercise> known) {
  final own = {for (final each in program.exercises) each.id: each};
  Object? pinOf(String? exerciseId, String key) {
    final mine = own[exerciseId], stored = known[exerciseId];
    if (mine == null || stored == null) return null;
    final value = _defaultOf(mine, key);
    return _equality.equals(value, _defaultOf(stored, key)) ? null : value;
  }

  final json = program.toJson();
  final slots = {
    for (final day in _maps(json['days']))
      for (final slot in _maps(day['slots'])) slot['id']! as String: slot,
  };
  final weeks = _maps(json['weeks']);
  for (final week in weeks) {
    final patches = week['patches'] as Map<String, Object?>? ?? const {};
    week['patches'] = {
      for (final MapEntry(key: id, :value) in patches.entries)
        id: _pinnedPatch(value! as Map<String, Object?>, slots[id], pinOf),
    };
  }
  for (final slot in slots.values) {
    for (final key in _keys) {
      if (slot[key] != null) continue;
      if (pinOf(slot['exercise'] as String?, key) case final pin?) {
        slot[key] = pin;
      }
    }
  }
  return Program.fromJson(json);
}

/// The lifter's swaps on a program whose slots now say more themselves: a
/// swap to another exercise takes off what [after] says about the old one
/// and [before] left to the exercise, and whose maximum its percentages
/// newly count from.
List<SlotChange> withoutPinsOfSwapped(
  List<SlotChange> changes, {
  required Program before,
  required Program after,
}) {
  final old = _slotsOf(before), fresh = _slotsOf(after);
  return [
    for (final change in changes)
      if (change.patch case final patch? when patch['exercise'] != null)
        SlotChange(
          slotId: change.slotId,
          cycle: change.cycle,
          weekNumber: change.weekNumber,
          dayId: change.dayId,
          changedAt: change.changedAt,
          patch: {
            ...patch,
            for (final key in const [..._keys, 'percentOf'])
              if (!patch.containsKey(key) &&
                  old[change.slotId]?[key] == null &&
                  fresh[change.slotId]?[key] != null)
                key: null,
          },
        )
      else
        change,
  ];
}

const _keys = ['note', 'subs'];

Object _defaultOf(Exercise exercise, String key) =>
    key == 'note' ? exercise.note ?? '' : exercise.substitutionIds;

/// A week's patch that takes the slot's own words off, or puts another
/// exercise in its place, leaves them to the exercise, too.
Map<String, Object?> _pinnedPatch(
  Map<String, Object?> patch,
  Map<String, Object?>? slot,
  Object? Function(String? exerciseId, String key) pinOf,
) {
  final exerciseId = (patch['exercise'] ?? slot?['exercise']) as String?;
  return {
    ...patch,
    for (final key in _keys)
      if (patch.containsKey(key)
          ? patch[key] == null
          : patch.containsKey('exercise') && slot?[key] == null)
        key: pinOf(exerciseId, key),
  };
}

Map<String, Map<String, Object?>> _slotsOf(Program program) => {
  for (final day in program.days)
    for (final slot in day.slots) slot.id: slot.toJson(),
};

List<Map<String, Object?>> _maps(Object? value) =>
    (value as List<Object?>? ?? const []).cast<Map<String, Object?>>();
