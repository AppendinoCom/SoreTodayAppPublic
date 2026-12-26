import '../model/routine.dart';
import '../model/slot.dart';

/// The place of each slot of [day] in its superset, by slot id: `A1`, `A2`
/// for the first superset, `B1`, `B2` for the next. An exercise on its own
/// has none, nor one whose partners the week leaves out.
Map<String, String> supersetPlaces(Routine day) {
  final groups = <String, List<Slot>>{};
  for (final slot in day.slots) {
    if (slot.supersetGroup case final group?) {
      (groups[group] ??= []).add(slot);
    }
  }
  final supersets = groups.values.where((slots) => slots.length > 1);
  return {
    for (final (at, slots) in supersets.indexed)
      for (final (place, slot) in slots.indexed)
        slot.id: '${String.fromCharCode(65 + at)}${place + 1}',
  };
}
