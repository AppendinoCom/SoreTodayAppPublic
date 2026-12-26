import 'routine_shelf.dart';

/// One entry of a short preview of the lifter's routines.
sealed class ShelfEntry {
  const ShelfEntry();
}

/// A routine in no folder.
class ShelfRoutine extends ShelfEntry {
  const ShelfRoutine(this.routineId);

  final String routineId;
}

/// A folder, standing for the routines in it.
class ShelfFolder extends ShelfEntry {
  const ShelfFolder(this.folder, {required this.count});

  final RoutineFolder folder;

  /// How many of the [known] routines it holds.
  final int count;
}

/// The first [limit] entries of [shelf] for a preview: the routines in no
/// folder in the lifter's order, then each folder as one entry (its
/// routines stay inside it). Only routines in [known] count; a folder with
/// none of them is left out.
List<ShelfEntry> shelfPreview(
  RoutineShelf shelf,
  Set<String> known, {
  int limit = 4,
}) {
  int countIn(RoutineFolder folder) =>
      shelf.routinesIn(folder.id).where(known.contains).length;
  final entries = <ShelfEntry>[
    for (final id in shelf.routinesIn(null))
      if (known.contains(id)) ShelfRoutine(id),
    for (final folder in shelf.folders)
      if (countIn(folder) > 0) ShelfFolder(folder, count: countIn(folder)),
  ];
  return entries.take(limit).toList();
}
