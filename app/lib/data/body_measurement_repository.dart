import 'package:drift/drift.dart';

import '../domain/body/measurement.dart';
import '../domain/week_plan/calendar_day.dart';
import 'db/app_database.dart';

/// The lifter's body measurements, one of each kind a day at most.
class BodyMeasurementRepository {
  BodyMeasurementRepository(this._db);

  final AppDatabase _db;

  /// Every measurement of a kind this app knows, oldest day first.
  Future<List<Measurement>> all() async {
    final rows = _db.select(_db.bodyMeasurements)
      ..orderBy([(row) => OrderingTerm.asc(row.day)]);
    return [for (final row in await rows.get()) ?_measurement(row)];
  }

  /// Saves a measurement, new or edited. Another of the same kind on the
  /// same day gives way to it.
  Future<void> save(Measurement measurement) => _db.transaction(() async {
    await (_db.delete(_db.bodyMeasurements)..where(
          (row) =>
              row.day.equals(measurement.day.toIso()) &
              row.kind.equals(measurement.kind.wire) &
              row.id.equals(measurement.id).not(),
        ))
        .go();
    await _db
        .into(_db.bodyMeasurements)
        .insertOnConflictUpdate(
          BodyMeasurementsCompanion.insert(
            id: measurement.id,
            day: measurement.day.toIso(),
            kind: measurement.kind.wire,
            value: measurement.value,
          ),
        );
  });

  /// Saves every measurement of [measurements] in one go.
  Future<void> saveAll(Iterable<Measurement> measurements) =>
      _db.transaction(() async {
        for (final measurement in measurements) {
          await save(measurement);
        }
      });

  Future<void> delete(String id) => (_db.delete(
    _db.bodyMeasurements,
  )..where((row) => row.id.equals(id))).go();

  Stream<void> changes() =>
      _db.tableUpdates(TableUpdateQuery.onAllTables([_db.bodyMeasurements]));
}

Measurement? _measurement(BodyMeasurementRow row) {
  final kind = MeasurementKind.ofWire(row.kind);
  if (kind == null) return null;
  return Measurement(
    id: row.id,
    day: CalendarDay.parse(row.day),
    kind: kind,
    value: row.value,
  );
}
