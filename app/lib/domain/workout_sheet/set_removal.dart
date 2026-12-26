import '../model/planned_set.dart';
import '../workout_sheet.dart';

/// Whether [line] may be taken out of the workout. The last set that
/// counts stays: without one there is nothing left to train, and the
/// exercise itself can be skipped or removed instead. Warm-ups go as long
/// as another set is left.
bool canRemoveLine(ExerciseSheet sheet, SetLine line) =>
    line.isWarmup ? sheet.lines.length > 1 : sheet.countedLines.length > 1;

/// How the sets of one kind are stored once one of them is taken out of a
/// workout.
class SetRemoval {
  const SetRemoval({required this.dropped, required this.removed});

  /// Sets cut from the end of the kind, the last ones first: added sets
  /// that are no longer there, or sets of a plan that is the workout's
  /// own.
  final int dropped;

  /// The indexes taken out but kept in place, so that the sets after them
  /// keep their own targets and their history (see
  /// `WorkoutExercise.removedSets`); sorted.
  final List<int> removed;
}

/// Takes the set at [index] out of [count] sets of one kind, [removed]
/// of them already out. Sets at [floor] and after may be cut from the
/// end: added sets, or all of them when the plan is the workout's own.
/// A set at the end goes for good, and with it any set already taken
/// out that it leaves at the end; one in between is only marked.
SetRemoval removeSetAt({
  required int index,
  required int count,
  required int floor,
  required List<int> removed,
}) {
  final out = {...removed, index};
  var end = count;
  while (end > floor && out.contains(end - 1)) {
    out.remove(end - 1);
    end--;
  }
  return SetRemoval(dropped: count - end, removed: [...out]..sort());
}

/// The number of index places the sets of [type] of [sheet] take, the
/// ones taken out included.
int setPlacesOf(ExerciseSheet sheet, SetType type) {
  var count = 0;
  for (final line in sheet.lines) {
    if (line.type == type && line.index >= count) count = line.index + 1;
  }
  for (final index in sheet.removedSets[type] ?? const <int>[]) {
    if (index >= count) count = index + 1;
  }
  return count;
}

/// How many sets of [type] the plan of [sheet] has.
int plannedCountOf(ExerciseSheet sheet, SetType type) =>
    sheet.slot?.sets.where((set) => set.type == type).length ?? 0;
