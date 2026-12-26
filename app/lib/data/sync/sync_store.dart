import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';

import '../../domain/sync/health_sync.dart';
import '../../domain/sync/pull_plan.dart';
import '../../domain/sync/push_plan.dart';
import '../../domain/sync/sync_collection.dart';
import '../../domain/sync/sync_rows.dart';
import '../../domain/sync/sync_scope.dart';
import '../db/app_database.dart';
import 'row_access.dart';
import 'row_places.dart';

/// The device's side of syncing: the outbox, and writing the server's rows
/// without logging them as the lifter's changes.
class SyncStore {
  SyncStore(this._db) : _rows = RowAccess(_db);

  final AppDatabase _db;
  final RowAccess _rows;

  /// Every change not sent yet.
  Future<List<OutboxEntry>> outbox() async => [
    for (final row in await _db.select(_db.syncOutbox).get())
      if (SyncCollection.ofWire(row.collection) case final collection?)
        OutboxEntry(
          collection: collection,
          id: row.rowId,
          parentId: row.parentId,
          changedAt: row.changedAt,
        ),
  ];

  /// Whether anything waits to go up: without [health], leaving out the
  /// health data that waits for the lifter to turn it on.
  Future<bool> hasChanges({required bool health}) async {
    final entries = await outbox();
    final held = {
      if (!health)
        for (final entry in entries)
          if (isHealthRow(entry.collection, entry.id)) entry.key,
    };
    if (entries.length > held.length) return true;
    // What is deleted here goes up either way.
    return (await live(held)).length < held.length;
  }

  /// When each waiting change was made.
  Future<Map<RowKey, String>> pending() async => {
    for (final entry in await outbox()) entry.key: entry.changedAt,
  };

  /// The present wire data of the rows of [keys] that exist here.
  Future<Map<RowKey, Map<String, Object?>>> live(Iterable<RowKey> keys) async {
    final found = <RowKey, Map<String, Object?>>{};
    final byCollection = keys.groupListsBy((key) => key.collection);
    for (final MapEntry(key: collection, value: some) in byCollection.entries) {
      final data = await _rows.read(collection, [for (final k in some) k.id]);
      for (final MapEntry(key: id, value: row) in data.entries) {
        found[(collection: collection, id: id)] = row;
      }
    }
    return found;
  }

  /// The workouts waiting to go up with every exercise and set they have
  /// here, as one just logged or taken back from a backup does. The server
  /// is told so: a backup has no ids for what is in a workout, so what it
  /// holds under one may be the same exercises under older ids.
  Future<Set<RowKey>> wholeWorkouts() async {
    final rows = await _db
        .customSelect(
          'SELECT w.id FROM sync_outbox o JOIN workouts w ON w.id = o.row_id '
          "WHERE o.collection = 'workouts' "
          'AND EXISTS (SELECT 1 FROM workout_exercises e '
          'WHERE e.workout_id = w.id) '
          'AND NOT EXISTS (SELECT 1 FROM workout_exercises e '
          'WHERE e.workout_id = w.id AND NOT EXISTS (SELECT 1 '
          "FROM sync_outbox eo WHERE eo.collection = 'workout_exercises' "
          'AND eo.row_id = e.id)) '
          'AND NOT EXISTS (SELECT 1 FROM logged_sets s '
          'JOIN workout_exercises e ON e.id = s.workout_exercise_id '
          'WHERE e.workout_id = w.id AND NOT EXISTS (SELECT 1 '
          "FROM sync_outbox so WHERE so.collection = 'logged_sets' "
          'AND so.row_id = s.id))',
        )
        .get();
    return {
      for (final row in rows)
        (collection: SyncCollection.workouts, id: row.read<String>('id')),
    };
  }

  /// The library exercises the account holds a change of, as of the last
  /// sync ([rememberLibraryChanges]).
  Future<Set<String>> libraryChanges() async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((row) => row.key.equals(libraryChangesKey))).getSingleOrNull();
    final ids = row == null ? null : jsonDecode(row.value);
    return {
      if (ids is List)
        for (final id in ids)
          if (id is String) id,
    };
  }

  /// Notes which library exercises carry a change, now that the account has
  /// what is here: putting one back as it came has to go up too.
  Future<void> rememberLibraryChanges() async {
    final changed = await _db
        .customSelect(
          "SELECT id FROM exercises WHERE source = 'library' AND "
          '(video_url IS NOT NULL OR note IS NOT NULL OR is_archived) '
          'ORDER BY id',
        )
        .get();
    final ids = [for (final row in changed) row.read<String>('id')];
    if (const SetEquality<String>().equals(
      ids.toSet(),
      await libraryChanges(),
    )) {
      return;
    }
    // Paused: what this device notes for itself is no change to send.
    await _paused(
      () => _db
          .into(_db.appSettings)
          .insertOnConflictUpdate(
            AppSettingsCompanion.insert(
              key: libraryChangesKey,
              value: jsonEncode(ids),
            ),
          ),
    );
  }

  /// Settles the outbox entries of [rows] as they were sent; a row changed
  /// again since stays.
  Future<void> settle(Iterable<({RowKey key, String changedAt})> rows) =>
      _db.transaction(() async {
        for (final row in rows) {
          await (_db.delete(_db.syncOutbox)..where(
                (entry) =>
                    entry.collection.equals(row.key.collection.wireName) &
                    entry.rowId.equals(row.key.id) &
                    entry.changedAt.equals(row.changedAt),
              ))
              .go();
        }
      });

  /// Logs [keys] and all that hangs under them as changed now, so they go
  /// up with the next push: rows the server turned out not to have, nor
  /// anything under them.
  Future<void> resend(Iterable<RowKey> keys) => _db.transaction(() async {
    final at = instantOf(DateTime.now());
    for (final key in keys) {
      if (!await _rows.exists(key.collection, key.id)) continue;
      await _log(key.collection, [key.id], at);
    }
  });

  Future<void> _log(
    SyncCollection collection,
    List<String> ids,
    String at,
  ) async {
    for (final id in ids) {
      await _db.customInsert(
        'INSERT OR REPLACE INTO sync_outbox '
        '(collection, row_id, parent_id, changed_at) VALUES (?, ?, NULL, ?)',
        variables: [
          Variable<String>(collection.wireName),
          Variable<String>(id),
          Variable<String>(at),
        ],
      );
      for (final child in SyncCollection.values) {
        if (child.parent != collection) continue;
        await _log(child, await _rows.idsUnder(child, id), at);
      }
    }
  }

  /// Applies one pull page and moves the cursor to [cursor], all at once.
  /// Returns whether anything of the lifter's data changed.
  Future<bool> applyPage(List<SyncRow> rows, {required int cursor}) =>
      _paused(() async {
        final local = await live([for (final row in rows) row.key]);
        final plan = planApply(
          withKeptHealthData(rows, local),
          pending: await pending(),
          local: local,
          libraryChanges: await libraryChanges(),
        );
        final changed = await _apply(plan.deletes, plan.writes);
        await _clear(plan.settled);
        await _db
            .update(_db.syncAccounts)
            .write(SyncAccountsCompanion(cursor: Value(cursor)));
        return changed;
      });

  /// Takes the server's rows over the device's own (rows the server did not
  /// take as sent) and settles their outbox entries.
  Future<bool> take(List<SyncRow> rows) => _paused(() async {
    final kept = withKeptHealthData(
      rows,
      await live([for (final row in rows) row.key]),
    );
    final changed = await _apply(
      [
        for (final row in kept.reversed)
          if (row.isDeleted) row,
      ],
      [
        for (final row in kept)
          if (!row.isDeleted) row,
      ],
    );
    await _clear({for (final row in rows) row.key});
    return changed;
  });

  Future<bool> _apply(List<SyncRow> deletes, List<SyncRow> writes) async {
    var changed = false;
    for (final row in deletes) {
      await _rows.delete(row.collection, row.id);
      await _unpark(row.key);
      changed = true;
    }
    final places = RowPlaces(_db, _rows);
    for (final row in writes) {
      changed = await _write(row, places) || changed;
    }
    return await _writeParked(places) || changed;
  }

  /// Writes [row], or parks it while its parent is not here.
  Future<bool> _write(SyncRow row, RowPlaces places) async {
    final parent = row.collection.parent;
    final parentId = row.collection.parentIdOf(row.id, row.data!);
    if (parent != null &&
        parentId != null &&
        !await _rows.exists(parent, parentId)) {
      await _db
          .into(_db.syncParked)
          .insertOnConflictUpdate(
            SyncParkedCompanion.insert(
              collection: row.collection.wireName,
              rowId: row.id,
              updatedAt: row.updatedAt,
              data: jsonEncode(row.data),
            ),
          );
      return false;
    }
    if (!await places.makeRoom(row)) return false;
    await _rows.write(row);
    await _unpark(row.key);
    return true;
  }

  /// Writes the parked rows whose parents have come, parents first.
  Future<bool> _writeParked(RowPlaces places) async {
    var changed = false;
    for (var round = 0; round < SyncCollection.values.length; round++) {
      final parked = [
        for (final row in await _db.select(_db.syncParked).get())
          if (SyncCollection.ofWire(row.collection) case final collection?)
            SyncRow(
              collection: collection,
              id: row.rowId,
              updatedAt: row.updatedAt,
              data: (jsonDecode(row.data) as Map).cast<String, Object?>(),
            ),
      ]..sort((a, b) => a.collection.index.compareTo(b.collection.index));
      var wrote = false;
      for (final row in parked) {
        if (await _write(row, places)) wrote = changed = true;
      }
      if (!wrote) break;
    }
    return changed;
  }

  Future<void> _unpark(RowKey key) =>
      (_db.delete(_db.syncParked)..where(
            (row) =>
                row.collection.equals(key.collection.wireName) &
                row.rowId.equals(key.id),
          ))
          .go();

  Future<void> _clear(Set<RowKey> keys) async {
    for (final key in keys) {
      await (_db.delete(_db.syncOutbox)..where(
            (row) =>
                row.collection.equals(key.collection.wireName) &
                row.rowId.equals(key.id),
          ))
          .go();
    }
  }

  /// Runs [work] in one transaction with the change log paused.
  Future<T> _paused<T>(Future<T> Function() work) => _db.transaction(() async {
    await _db.customStatement('PRAGMA defer_foreign_keys = ON');
    await _db
        .into(_db.syncPauses)
        .insertOnConflictUpdate(SyncPausesCompanion.insert(id: const Value(1)));
    try {
      return await work();
    } finally {
      await _db.delete(_db.syncPauses).go();
    }
  });
}
