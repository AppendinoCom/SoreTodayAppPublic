import 'routine_shelf.dart';

/// One row of the routines list as the lifter sees it.
sealed class ShelfRow {
  const ShelfRow();

  /// A key unique in the list.
  String get key;
}

/// A folder's heading, with how many routines it holds.
class FolderRow extends ShelfRow {
  const FolderRow(this.folder, {required this.count, required this.collapsed});

  final RoutineFolder folder;
  final int count;
  final bool collapsed;

  @override
  String get key => 'folder:${folder.id}';
}

/// The heading of the routines in no folder; only there when there are
/// folders. It cannot be moved.
class UnfiledRow extends ShelfRow {
  const UnfiledRow({required this.count});

  final int count;

  @override
  String get key => 'unfiled';
}

/// A routine, in the folder it is in.
class RoutineRow extends ShelfRow {
  const RoutineRow(this.routineId, this.folderId);

  final String routineId;
  final String? folderId;

  @override
  String get key => 'routine:$routineId';
}

/// The rows of [shelf]: each folder's heading and, unless the folder is in
/// [collapsed], its routines; then the unfiled routines under their own
/// heading. Without folders, just the routines.
List<ShelfRow> shelfRows(RoutineShelf shelf, Set<String> collapsed) {
  RoutineRow row(String id, String? folderId) => RoutineRow(id, folderId);
  if (shelf.folders.isEmpty) {
    return [for (final id in shelf.routinesIn(null)) row(id, null)];
  }
  final unfiled = shelf.routinesIn(null);
  return [
    for (final folder in shelf.folders) ...[
      FolderRow(
        folder,
        count: shelf.routinesIn(folder.id).length,
        collapsed: collapsed.contains(folder.id),
      ),
      if (!collapsed.contains(folder.id))
        for (final id in shelf.routinesIn(folder.id)) row(id, folder.id),
    ],
    UnfiledRow(count: unfiled.length),
    for (final id in unfiled) row(id, null),
  ];
}

/// [shelf] after the row at [from] of [rows] was dragged to [to] (an
/// index in the list without that row, as a reorderable list reports it).
///
/// - A routine lands in the folder whose heading is the nearest above it,
///   unfiled under the unfiled heading. Above the first heading it joins
///   the first folder. Dropped right under a collapsed folder it goes
///   first into that folder.
/// - A folder moves among the folders and takes its routines along.
/// - The unfiled heading stays where it is.
RoutineShelf moveShelfRow(
  RoutineShelf shelf,
  List<ShelfRow> rows,
  int from,
  int to,
) {
  if (from < 0 || from >= rows.length) return shelf;
  final moved = rows[from];
  if (moved is UnfiledRow) return shelf;
  final list = [...rows]..removeAt(from);
  list.insert(to.clamp(0, list.length), moved);
  return switch (moved) {
    FolderRow() => _foldersAsIn(shelf, list),
    RoutineRow() => _routinesAsIn(shelf, list),
    UnfiledRow() => shelf,
  };
}

RoutineShelf _foldersAsIn(RoutineShelf shelf, List<ShelfRow> list) =>
    RoutineShelf(
      folders: [
        for (final row in list)
          if (row is FolderRow) row.folder,
      ],
      routines: shelf.routines,
    );

RoutineShelf _routinesAsIn(RoutineShelf shelf, List<ShelfRow> list) {
  final shown = <String?, List<String>>{};
  String? current = shelf.folders.isEmpty ? null : shelf.folders.first.id;
  for (final row in list) {
    switch (row) {
      case FolderRow(:final folder):
        current = folder.id;
      case UnfiledRow():
        current = null;
      case RoutineRow(:final routineId):
        (shown[current] ??= []).add(routineId);
    }
  }
  final visible = {for (final ids in shown.values) ...ids};
  List<FiledRoutine> filed(String? folderId) => [
    for (final id in shown[folderId] ?? const <String>[])
      FiledRoutine(id, folderId),
    // Routines of a collapsed folder are not in the list; they stay.
    for (final id in shelf.routinesIn(folderId))
      if (!visible.contains(id)) FiledRoutine(id, folderId),
  ];
  return RoutineShelf(
    folders: shelf.folders,
    routines: [
      for (final folder in shelf.folders) ...filed(folder.id),
      ...filed(null),
    ],
  );
}
