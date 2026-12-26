import '../model/routine.dart';
import '../workout_sheet.dart';

/// Where a sheet stands in the lifter's own order of a workout: the plan
/// slot it is done for, or, for an exercise outside the plan, its key.
String sheetPlace(ExerciseSheet sheet) => sheet.slot?.id ?? sheet.key;

/// The sheets that move together: a planned exercise with what was logged
/// for its slot before a swap, every other sheet on its own.
List<List<ExerciseSheet>> _units(List<ExerciseSheet> sheets) {
  final units = <List<ExerciseSheet>>[];
  for (final sheet in sheets) {
    final owner = units.lastOrNull?.first.slot?.id;
    final isLeftover = sheet.slot == null && sheet.slotId != null;
    if (isLeftover && owner == sheet.slotId) {
      units.last.add(sheet);
    } else {
      units.add([sheet]);
    }
  }
  return units;
}

String? _groupOf(List<ExerciseSheet> unit) => unit.first.supersetGroup;

/// Puts [sheets] in the lifter's [order] of places (see [sheetPlace]).
///
/// What the order does not name keeps its own order after what it names,
/// so an exercise added after a move comes last. The members of a
/// superset stay together, where its first member stands.
List<ExerciseSheet> orderSheets(
  List<ExerciseSheet> sheets,
  List<String>? order,
) {
  if (order == null || order.isEmpty) return sheets;
  final rank = {for (final (index, place) in order.indexed) place: index};
  final units = _units(sheets);
  final named =
      [
        for (final unit in units)
          if (rank.containsKey(sheetPlace(unit.first))) unit,
      ]..sort(
        (a, b) =>
            rank[sheetPlace(a.first)]!.compareTo(rank[sheetPlace(b.first)]!),
      );
  final sorted = [
    ...named,
    for (final unit in units)
      if (!rank.containsKey(sheetPlace(unit.first))) unit,
  ];
  return [for (final unit in _gathered(sorted)) ...unit];
}

/// [units] with every superset's members right after its first one.
List<List<ExerciseSheet>> _gathered(List<List<ExerciseSheet>> units) {
  final placed = <List<ExerciseSheet>>{};
  final result = <List<ExerciseSheet>>[];
  for (final unit in units) {
    if (placed.contains(unit)) continue;
    final group = _groupOf(unit);
    final members = group == null
        ? [unit]
        : [
            for (final other in units)
              if (_groupOf(other) == group) other,
          ];
    for (final member in members) {
      if (placed.add(member)) result.add(member);
    }
  }
  return result;
}

/// The rows of a workout to drag into another order: a superset is one
/// row, every other exercise is a row of its own.
List<List<ExerciseSheet>> reorderBlocks(List<ExerciseSheet> sheets) {
  final blocks = <List<List<ExerciseSheet>>>[];
  for (final unit in _units(sheets)) {
    final group = _groupOf(unit);
    final last = blocks.lastOrNull;
    if (group != null && last != null && _groupOf(last.last) == group) {
      last.add(unit);
    } else {
      blocks.add([unit]);
    }
  }
  return [
    for (final block in blocks) [for (final unit in block) unit.first],
  ];
}

/// The order of places after the block at [from] of [blocks] is moved so
/// that it ends up at index [to].
List<String> placesAfterMove(
  List<List<ExerciseSheet>> blocks,
  int from,
  int to,
) {
  final moved = [...blocks];
  final block = moved.removeAt(from);
  moved.insert(to.clamp(0, moved.length), block);
  return [
    for (final block in moved)
      for (final sheet in block) sheetPlace(sheet),
  ];
}

/// [plan] with its slots in the order of [places]; a slot not among them
/// keeps its own order after the others.
Routine withSlotOrder(Routine plan, List<String> places) {
  final rank = {for (final (index, place) in places.indexed) place: index};
  final named = [
    for (final slot in plan.slots)
      if (rank.containsKey(slot.id)) slot,
  ]..sort((a, b) => rank[a.id]!.compareTo(rank[b.id]!));
  return plan.copyWith(
    slots: [
      ...named,
      for (final slot in plan.slots)
        if (!rank.containsKey(slot.id)) slot,
    ],
  );
}
