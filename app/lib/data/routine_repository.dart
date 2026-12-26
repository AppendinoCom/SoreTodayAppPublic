import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/model/routine.dart';
import 'db/app_database.dart';

/// A routine of the lifter's own as it is stored.
class StoredRoutine {
  const StoredRoutine({
    required this.routine,
    required this.createdAt,
    required this.updatedAt,
    this.lastTrainedAt,
    this.folderId,
  });

  final Routine routine;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// The folder it is filed in; `null` for none.
  final String? folderId;

  /// When a workout was last started from it; `null` for never.
  final DateTime? lastTrainedAt;
}

/// The lifter's routines outside any program, in the order they keep them.
class RoutineRepository {
  RoutineRepository(this._db);

  final AppDatabase _db;

  /// Every routine, in the lifter's order.
  Future<List<StoredRoutine>> all() async {
    final rows =
        await (_db.select(_db.routines)..orderBy([
              (r) => OrderingTerm.asc(r.sortOrder),
              (r) => OrderingTerm.asc(r.createdAt),
            ]))
            .get();
    final lastStart = _db.workouts.startedAt.max();
    final trained = _db.selectOnly(_db.workouts)
      ..addColumns([_db.workouts.routineId, lastStart])
      ..where(_db.workouts.routineId.isNotNull())
      ..groupBy([_db.workouts.routineId]);
    final lastTrained = {
      for (final row in await trained.get())
        row.read(_db.workouts.routineId)!: row.read(lastStart),
    };
    return [
      for (final row in rows)
        StoredRoutine(
          routine: _routineOf(row),
          createdAt: row.createdAt,
          updatedAt: row.updatedAt,
          lastTrainedAt: lastTrained[row.id],
          folderId: row.folderId,
        ),
    ];
  }

  Future<Routine?> find(String id) async {
    final row = await (_db.select(
      _db.routines,
    )..where((r) => r.id.equals(id))).getSingleOrNull();
    return row == null ? null : _routineOf(row);
  }

  /// Stores a routine: a new one goes to the end of the list, into the
  /// folder [folderId] if one is given. One stored before keeps its place,
  /// its folder and the moment it was made.
  Future<void> save(
    Routine routine, {
    required DateTime at,
    String? folderId,
  }) => _db.transaction(() async {
    final existing = await (_db.select(
      _db.routines,
    )..where((r) => r.id.equals(routine.id))).getSingleOrNull();
    if (existing == null) {
      await _db
          .into(_db.routines)
          .insert(
            RoutinesCompanion.insert(
              id: routine.id,
              name: routine.name,
              document: _document(routine),
              sortOrder: await _nextOrder(),
              createdAt: at.toUtc(),
              updatedAt: at.toUtc(),
              folderId: Value(folderId),
            ),
          );
      return;
    }
    await (_db.update(
      _db.routines,
    )..where((r) => r.id.equals(routine.id))).write(
      RoutinesCompanion(
        name: Value(routine.name),
        document: Value(_document(routine)),
        updatedAt: Value(at.toUtc()),
      ),
    );
  });

  /// Puts routines back from a backup, in the order given, after the ones
  /// that are here and not in it. One stored under the same id is replaced.
  Future<void> restoreAll(Iterable<StoredRoutine> routines) =>
      _db.transaction(() async {
        final all = routines.toList();
        await (_db.delete(_db.routines)..where(
              (r) => r.id.isIn([for (final entry in all) entry.routine.id]),
            ))
            .go();
        var order = await _nextOrder();
        for (final entry in all) {
          await _db
              .into(_db.routines)
              .insert(
                RoutinesCompanion.insert(
                  id: entry.routine.id,
                  name: entry.routine.name,
                  document: _document(entry.routine),
                  sortOrder: order++,
                  createdAt: entry.createdAt.toUtc(),
                  updatedAt: entry.updatedAt.toUtc(),
                  folderId: Value(entry.folderId),
                ),
              );
        }
      });

  /// Deletes a routine. Workouts started from it keep their own plan.
  Future<void> delete(String id) =>
      (_db.delete(_db.routines)..where((r) => r.id.equals(id))).go();

  /// Puts the routines in the order of [ids]; any left out follow in the
  /// order they had.
  Future<void> reorder(List<String> ids) => _db.transaction(() async {
    final rows = await (_db.select(
      _db.routines,
    )..orderBy([(r) => OrderingTerm.asc(r.sortOrder)])).get();
    final ordered = [
      ...ids.where((id) => rows.any((row) => row.id == id)),
      for (final row in rows)
        if (!ids.contains(row.id)) row.id,
    ];
    for (final (index, id) in ordered.indexed) {
      await (_db.update(_db.routines)..where((r) => r.id.equals(id))).write(
        RoutinesCompanion(sortOrder: Value(index)),
      );
    }
  });

  /// Fires whenever a routine or a folder changes or a workout is started
  /// from a routine.
  Stream<void> changes() => _db.tableUpdates(
    TableUpdateQuery.onAllTables([
      _db.routines,
      _db.routineFolders,
      _db.workouts,
    ]),
  );

  Future<int> _nextOrder() async {
    final last = _db.routines.sortOrder.max();
    final query = _db.selectOnly(_db.routines)..addColumns([last]);
    return ((await query.map((row) => row.read(last)).getSingle()) ?? -1) + 1;
  }

  static String _document(Routine routine) => jsonEncode(routine.toJson());

  static Routine _routineOf(RoutineRow row) =>
      Routine.fromJson(jsonDecode(row.document) as Map<String, Object?>);
}
