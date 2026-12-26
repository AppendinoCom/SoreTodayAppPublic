import '../../model/slot.dart';
import '../set_edits.dart';
import 'day_weeks.dart';

/// The JSON merge patch that turns [before] into [after] (see
/// `applySlotPatch`): the fields that changed, with `null` for a field
/// [after] no longer has. Empty when nothing changed.
Map<String, Object?> slotEditPatch(Slot before, Slot after) {
  final from = fieldsOf(before), to = fieldsOf(after);
  return {for (final key in changedFields(from, to)) key: to[key]};
}

/// [later] laid over [earlier]: a field either names is patched, the
/// later one winning.
Map<String, Object?> mergeSlotPatches(
  Map<String, Object?>? earlier,
  Map<String, Object?> later,
) => {...?earlier, ...later};

/// The patch that keeps the change from [before] to [after] for later
/// weeks of a program: the fields that changed, except the sets, which are
/// said as edits each week lays over its own planned sets (see
/// `applySetEdits`). Empty when nothing changed.
Map<String, Object?> lastingSlotPatch(Slot before, Slot after) {
  final patch = slotEditPatch(before, after)
    ..removeWhere((key, _) => setFieldKeys.contains(key));
  final edits = setEditsBetween(before, after);
  return {...patch, if (edits.isNotEmpty) setEditsKey: edits};
}

/// [later] laid over [earlier], both lasting patches: a field either names
/// goes to the later one, and the set edits of both apply, the earlier
/// ones first.
Map<String, Object?> composeSlotPatches(
  Map<String, Object?>? earlier,
  Map<String, Object?> later,
) {
  final first = earlier?[setEditsKey], second = later[setEditsKey];
  final edits = [
    if (first is List<Object?>) ...first,
    if (second is List<Object?>) ...second,
  ];
  return {...?earlier, ...later, if (edits.isNotEmpty) setEditsKey: edits};
}
