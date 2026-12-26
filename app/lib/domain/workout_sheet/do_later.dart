import '../workout_sheet.dart';
import 'sheet_order.dart';
import 'workout_focus.dart';

/// Putting an exercise off while its equipment is taken.
class LaterMove {
  const LaterMove({required this.first, required this.places});

  /// What is done meanwhile: the exercises with sets left of the block
  /// that takes the turn, more than one for a superset.
  final List<ExerciseSheet> first;

  /// The order of the workout's places after the move (see `sheetPlace`):
  /// the exercise put off stands right after [first], so finishing them
  /// leads back to it.
  final List<String> places;
}

/// How the exercise [key] of [sheets] is put off: the next exercise below
/// with sets left takes its turn, or the first one above when nothing is
/// left below. One that [canDoNow] turns down is passed over: it waits for
/// the same equipment. A superset moves whole and is done whole. `null`
/// when there is nothing to do first.
LaterMove? laterMoveOf(
  List<ExerciseSheet> sheets,
  String key, {
  required bool Function(ExerciseSheet sheet) canDoNow,
}) {
  final blocks = reorderBlocks(sheets);
  final from = blocks.indexWhere(
    (block) => block.any((sheet) => sheet.key == key),
  );
  if (from < 0) return null;
  for (final (index, block) in [
    ...blocks.indexed.skip(from + 1),
    ...blocks.indexed.take(from),
  ]) {
    final open = block.where(hasSetsLeft).toList();
    if (open.isEmpty || !open.every(canDoNow)) continue;
    return LaterMove(
      first: open,
      // Below, the block moves up by one once the exercise is out.
      places: placesAfterMove(blocks, from, index > from ? index : index + 1),
    );
  }
  return null;
}
