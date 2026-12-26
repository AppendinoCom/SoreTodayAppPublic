import 'package:drift/drift.dart';

import '../../domain/sync/health_sync.dart';
import '../../domain/sync/sync_collection.dart';
import '../../domain/sync/sync_rows.dart';
import '../../domain/sync/sync_scope.dart';
import '../db/app_database.dart';
import '../exercise_library_service.dart' show libraryVersionKey;
import 'table_specs.dart';

/// Which account the data on this device belongs to, and how far it has
/// synced.
class AccountStore {
  AccountStore(this._db);

  final AppDatabase _db;

  Future<SyncAccountRow?> _row() =>
      (_db.select(_db.syncAccounts)..limit(1)).getSingleOrNull();

  /// The account that owns the data here; `null` before the first sign-in.
  Future<String?> owner() async => (await _row())?.userId;

  /// The server's change counter as of the last page pulled.
  Future<int> cursor() async => (await _row())?.cursor ?? 0;

  Future<DateTime?> lastSyncedAt() async => (await _row())?.lastSyncedAt;

  /// Whether health data goes up to the account ([isHealthRow]); `null`
  /// while the lifter has not said. The answer is this device's and this
  /// account's: another account, or the same one on a new device, is asked
  /// again.
  Future<bool?> sendsHealth() async => (await _row())?.sendsHealth;

  Future<void> setSendsHealth({required bool sends}) => _db
      .update(_db.syncAccounts)
      .write(SyncAccountsCompanion(sendsHealth: Value(sends)));

  /// Whether something about the account changed: signed in or out, or
  /// synced again.
  Stream<void> changes() =>
      _db.tableUpdates(TableUpdateQuery.onTable(_db.syncAccounts));

  Future<void> markSynced(DateTime at) => _db
      .update(_db.syncAccounts)
      .write(SyncAccountsCompanion(lastSyncedAt: Value(at.toUtc())));

  /// Whether the device holds data of the lifter's: anything but settings
  /// and the bundled library as it came.
  Future<bool> hasData() async {
    for (final spec in syncTableSpecs) {
      if (spec.collection == SyncCollection.settings) continue;
      final plain = spec.collection == SyncCollection.exercises
          ? " WHERE NOT (source = 'library' AND video_url IS NULL "
                'AND note IS NULL AND NOT is_archived)'
          : '';
      final row = await _db
          .customSelect('SELECT 1 FROM ${spec.table}$plain LIMIT 1')
          .getSingleOrNull();
      if (row != null) return true;
    }
    return false;
  }

  /// Makes the data here [userId]'s. With [sendAll], every row there is
  /// goes up with the next push, as if just written (the first sign-in of
  /// a device with data); without, only what changes from now on.
  Future<void> adopt(String userId, {required bool sendAll}) =>
      _db.transaction(() async {
        await _db.delete(_db.syncAccounts).go();
        await _db.delete(_db.syncOutbox).go();
        await _db.delete(_db.syncParked).go();
        await _forgetLibraryChanges();
        await _db
            .into(_db.syncAccounts)
            .insert(SyncAccountsCompanion.insert(userId: userId));
        if (sendAll) await _logEverything();
      });

  /// Forgets the account: after it was deleted, the data here belongs to
  /// nobody, and the next account to sign in may take it.
  Future<void> forget() => _db.transaction(() async {
    await _db.delete(_db.syncAccounts).go();
    await _db.delete(_db.syncOutbox).go();
    await _db.delete(_db.syncParked).go();
    await _forgetLibraryChanges();
  });

  /// What the last account held of the library says nothing of the next.
  Future<void> _forgetLibraryChanges() => (_db.delete(
    _db.appSettings,
  )..where((row) => row.key.equals(libraryChangesKey))).go();

  /// Deletes the lifter's data on this device, without sending the
  /// deletions anywhere, and hands the device to [userId]: another account
  /// signed in and the lifter chose its data over what was here. The
  /// device's own settings stay.
  Future<void> replaceWith(String userId) => _db.transaction(() async {
    await _db.customStatement('PRAGMA defer_foreign_keys = ON');
    await _db
        .into(_db.syncPauses)
        .insertOnConflictUpdate(SyncPausesCompanion.insert(id: const Value(1)));
    for (final spec in syncTableSpecs.reversed) {
      final isSettings = spec.collection == SyncCollection.settings;
      final marks = deviceOnlySettings.map((_) => '?').join(', ');
      await _db.customUpdate(
        'DELETE FROM ${spec.table}'
        '${isSettings ? ' WHERE key NOT IN ($marks)' : ''}',
        variables: [
          if (isSettings)
            for (final key in deviceOnlySettings) Variable<String>(key),
        ],
        updates: {
          _db.allTables.firstWhere((t) => t.actualTableName == spec.table),
        },
        updateKind: UpdateKind.delete,
      );
    }
    // The bundled library went with the rest. Without its version the app
    // brings all of it back, even once the new account's rows are here.
    await (_db.delete(
      _db.appSettings,
    )..where((row) => row.key.equals(libraryVersionKey))).go();
    await _db.delete(_db.syncPauses).go();
    await adopt(userId, sendAll: false);
  });

  Future<void> _logEverything() async {
    final now = instantOf(DateTime.now());
    for (final spec in syncTableSpecs) {
      await _db.customInsert(
        'INSERT OR REPLACE INTO sync_outbox '
        '(collection, row_id, parent_id, changed_at) '
        "SELECT '${spec.collection.wireName}', ${spec.idText}, "
        '${spec.parentColumn == null ? 'NULL' : '"${spec.parentColumn}"'}, ? '
        'FROM ${spec.table}',
        variables: [Variable<String>(now)],
      );
    }
  }
}
