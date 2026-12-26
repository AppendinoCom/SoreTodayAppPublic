import 'dart:convert';

import '../../domain/sync/erased_part.dart';
import '../db/app_database.dart';

/// Where [ErasureStore] remembers what the server still has to erase; a
/// setting of this device only.
const erasuresOwedKey = 'sync.erasures';

/// What the lifter deleted for good on this phone and the account's server
/// has yet to erase. The deletions themselves go up as rows; without this
/// the server would keep what they held, as it does for one deleted
/// workout.
class ErasureStore {
  ErasureStore(this._db);

  final AppDatabase _db;

  /// Remembers that [parts] were deleted, when the data here belongs to an
  /// account. Call it in the transaction that deletes them.
  Future<void> owe(Set<ErasedPart> parts) => _db.transaction(() async {
    final row = await (_db.select(
      _db.syncAccounts,
    )..limit(1)).getSingleOrNull();
    if (row == null) return;
    final all = {...await owed(row.userId), ...parts};
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: erasuresOwedKey,
            value: jsonEncode({
              'account': row.userId,
              'parts': [for (final part in all) part.name],
            }),
          ),
        );
  });

  /// What the server of [account] has yet to erase; nothing of what was
  /// deleted while the data belonged to another account.
  Future<Set<ErasedPart>> owed(String? account) async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((row) => row.key.equals(erasuresOwedKey))).getSingleOrNull();
    if (row == null) return const {};
    final value = jsonDecode(row.value);
    if (value is! Map || account == null || value['account'] != account) {
      return const {};
    }
    return {
      if (value['parts'] case final List<Object?> parts)
        for (final part in parts) ?ErasedPart.ofName(part),
    };
  }

  Future<void> done() => (_db.delete(
    _db.appSettings,
  )..where((row) => row.key.equals(erasuresOwedKey))).go();
}
