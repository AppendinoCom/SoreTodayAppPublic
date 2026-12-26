import 'package:drift/drift.dart';

import '../domain/routine_folders/routine_shelf.dart';
import 'db/app_database.dart';

/// The folders the lifter files their routines in, and where each routine
/// stands among them.
class RoutineFolderRepository {
  RoutineFolderRepository(this._db);

  final AppDatabase _db;

  /// Every folder, in the lifter's order.
  Future<List<RoutineFolder>> folders() async => [
    for (final row
        in await (_db.select(_db.routineFolders)..orderBy([
              (f) => OrderingTerm.asc(f.sortOrder),
              (f) => OrderingTerm.asc(f.createdAt),
            ]))
            .get())
      RoutineFolder(id: row.id, name: row.name),
  ];

  /// The folders and every routine's place among them.
  Future<RoutineShelf> shelf() async {
    final routines =
        await (_db.select(_db.routines)..orderBy([
              (r) => OrderingTerm.asc(r.sortOrder),
              (r) => OrderingTerm.asc(r.createdAt),
            ]))
            .get();
    return RoutineShelf(
      folders: await folders(),
      routines: [
        for (final row in routines) FiledRoutine(row.id, row.folderId),
      ],
    );
  }

  /// A new folder [name] with [id], after the others.
  Future<void> create(String id, String name, {required DateTime at}) async {
    final last = _db.routineFolders.sortOrder.max();
    final query = _db.selectOnly(_db.routineFolders)..addColumns([last]);
    final order = (await query.map((row) => row.read(last)).getSingle()) ?? -1;
    await _db
        .into(_db.routineFolders)
        .insert(
          RoutineFoldersCompanion.insert(
            id: id,
            name: name,
            sortOrder: order + 1,
            createdAt: at.toUtc(),
            updatedAt: at.toUtc(),
          ),
        );
  }

  Future<void> rename(String id, String name, {required DateTime at}) =>
      (_db.update(_db.routineFolders)..where((f) => f.id.equals(id))).write(
        RoutineFoldersCompanion(name: Value(name), updatedAt: Value(at)),
      );

  /// Deletes the folder; its routines stay, in no folder.
  Future<void> delete(String id) => _db.transaction(() async {
    final shelf = await this.shelf();
    await _write(shelf.withoutFolder(id));
    await (_db.delete(_db.routineFolders)..where((f) => f.id.equals(id))).go();
  });

  /// Puts folders and routines in the order and folders of [shelf]. Only
  /// rows that change are written, so only they go to the account.
  Future<void> save(RoutineShelf shelf) => _db.transaction(() => _write(shelf));

  /// Puts folders from a backup back, in the order given, after the ones
  /// that are here and not in it. One stored under the same id is replaced.
  Future<void> restoreAll(
    List<RoutineFolder> folders, {
    required DateTime at,
  }) => _db.transaction(() async {
    final ids = [for (final folder in folders) folder.id];
    final kept = [
      for (final folder in await this.folders())
        if (!ids.contains(folder.id)) folder,
    ];
    await (_db.delete(_db.routineFolders)..where((f) => f.id.isIn(ids))).go();
    for (final (index, folder) in [...kept, ...folders].indexed) {
      await _db
          .into(_db.routineFolders)
          .insertOnConflictUpdate(
            RoutineFoldersCompanion.insert(
              id: folder.id,
              name: folder.name,
              sortOrder: index,
              createdAt: at.toUtc(),
              updatedAt: at.toUtc(),
            ),
          );
    }
  });

  Future<void> _write(RoutineShelf shelf) async {
    final folders = {
      for (final row in await _db.select(_db.routineFolders).get()) row.id: row,
    };
    for (final (index, folder) in shelf.folders.indexed) {
      if (folders[folder.id]?.sortOrder == index) continue;
      await (_db.update(_db.routineFolders)
            ..where((f) => f.id.equals(folder.id)))
          .write(RoutineFoldersCompanion(sortOrder: Value(index)));
    }
    final routines = {
      for (final row in await _db.select(_db.routines).get()) row.id: row,
    };
    for (final (index, filed) in shelf.routines.indexed) {
      final row = routines[filed.routineId];
      if (row == null) continue;
      if (row.sortOrder == index && row.folderId == filed.folderId) continue;
      await (_db.update(
        _db.routines,
      )..where((r) => r.id.equals(filed.routineId))).write(
        RoutinesCompanion(
          sortOrder: Value(index),
          folderId: Value(filed.folderId),
        ),
      );
    }
  }
}
