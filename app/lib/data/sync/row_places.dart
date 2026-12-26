import 'package:drift/drift.dart';

import '../../domain/sync/sync_collection.dart';
import '../../domain/sync/sync_rows.dart';
import '../db/app_database.dart';
import 'row_access.dart';

/// Rows that hold a place only one row may hold here: a set's place among
/// the sets of its exercise, a day's weigh-in, a day's measurement of a
/// kind. The server keeps both rows
/// when two devices fill one place; the device makes room before writing.
class RowPlaces {
  RowPlaces(this._db, this._rows);

  final AppDatabase _db;
  final RowAccess _rows;

  /// Makes room for [row]; `false` when it is not to be written at all.
  Future<bool> makeRoom(SyncRow row) => switch (row.collection) {
    SyncCollection.loggedSets => _roomForSet(row),
    SyncCollection.bodyWeights => _roomForWeighIn(row),
    SyncCollection.bodyMeasurements => _roomForMeasurement(row),
    _ => Future.value(true),
  };

  /// Another set in the place moves to the next free place of its type,
  /// as the server moves the later of two sets logged in one place. Its
  /// own change, if one waits, still goes up.
  Future<bool> _roomForSet(SyncRow row) async {
    final data = row.data!;
    final place = [
      Variable<String>(data['workout_exercise_id'] as String?),
      Variable<String>(data['type'] as String?),
    ];
    final other = await _db
        .customSelect(
          'SELECT id FROM logged_sets WHERE workout_exercise_id = ? '
          'AND type = ? AND set_index = ? AND id <> ?',
          variables: [
            ...place,
            Variable<int>((data['set_index'] as num?)?.toInt()),
            Variable<String>(row.id),
          ],
        )
        .getSingleOrNull();
    if (other == null) return true;
    final last = await _db
        .customSelect(
          'SELECT MAX(set_index) AS last FROM logged_sets '
          'WHERE workout_exercise_id = ? AND type = ?',
          variables: place,
        )
        .getSingle();
    final next =
        [
          last.readNullable<int>('last') ?? 0,
          (data['set_index'] as num?)?.toInt() ?? 0,
        ].reduce((a, b) => a > b ? a : b) +
        1;
    await _db.customUpdate(
      'UPDATE logged_sets SET set_index = ? WHERE id = ?',
      variables: [Variable<int>(next), Variable<String>(other.read('id'))],
      updates: {_db.loggedSets},
    );
    return true;
  }

  /// The app keeps one weigh-in a day.
  Future<bool> _roomForWeighIn(SyncRow row) => _roomForOne(
    row,
    'SELECT id FROM body_weights WHERE day = ? AND id <> ?',
    [Variable<String>(row.data!['day'] as String?), Variable<String>(row.id)],
  );

  /// The app keeps one measurement of a kind a day.
  Future<bool> _roomForMeasurement(SyncRow row) => _roomForOne(
    row,
    'SELECT id FROM body_measurements WHERE day = ? AND kind = ? AND id <> ?',
    [
      Variable<String>(row.data!['day'] as String?),
      Variable<String>(row.data!['kind'] as String?),
      Variable<String>(row.id),
    ],
  );

  /// Makes room for [row] where [query] finds the row in its place. A row
  /// of this device that has not gone up yet stays (it is the later one);
  /// otherwise the server's takes the place.
  Future<bool> _roomForOne(
    SyncRow row,
    String query,
    List<Variable<Object>> variables,
  ) async {
    final other = await _db
        .customSelect(query, variables: variables)
        .getSingleOrNull();
    if (other == null) return true;
    final id = other.read<String>('id');
    final waiting = await _db
        .customSelect(
          'SELECT 1 FROM sync_outbox WHERE collection = ? AND row_id = ?',
          variables: [
            Variable<String>(row.collection.wireName),
            Variable<String>(id),
          ],
        )
        .getSingleOrNull();
    if (waiting != null) return false;
    await _rows.delete(row.collection, id);
    return true;
  }
}
