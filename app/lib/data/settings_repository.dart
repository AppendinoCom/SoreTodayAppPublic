import 'dart:convert';

import 'db/app_database.dart';

/// The lifter's settings on this device, by key. Values are anything JSON
/// can hold; what a key means is up to the feature that owns it.
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  Future<Map<String, Object?>> all() async => {
    for (final row in await _db.select(_db.appSettings).get())
      row.key: jsonDecode(row.value),
  };

  /// Stores [value] under [key]; `null` forgets the setting.
  Future<void> put(String key, Object? value) async {
    if (value == null) {
      await (_db.delete(
        _db.appSettings,
      )..where((row) => row.key.equals(key))).go();
      return;
    }
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(key: key, value: jsonEncode(value)),
        );
  }
}
