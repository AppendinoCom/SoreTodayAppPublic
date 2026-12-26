import 'package:drift/drift.dart';

import '../domain/body_weight/body_weight.dart';
import '../domain/health/health_body.dart';
import '../domain/week_plan/calendar_day.dart';
import 'db/app_database.dart';

/// The lifter's weigh-ins, one per day at most.
class BodyWeightRepository {
  BodyWeightRepository(this._db);

  final AppDatabase _db;

  /// Every weigh-in, oldest first.
  Future<List<WeighIn>> all() async {
    final rows = _db.select(_db.bodyWeights)
      ..orderBy([(row) => OrderingTerm.asc(row.day)]);
    return [for (final row in await rows.get()) _weighIn(row)];
  }

  /// The newest weigh-in, or `null` when there is none.
  Future<WeighIn?> latest() async {
    final row =
        await (_db.select(_db.bodyWeights)
              ..orderBy([(row) => OrderingTerm.desc(row.day)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _weighIn(row);
  }

  /// Saves a weigh-in, new or edited. Another weigh-in on the same day
  /// gives way to it.
  Future<void> save(WeighIn weighIn) => _db.transaction(() async {
    await (_db.delete(_db.bodyWeights)..where(
          (row) =>
              row.day.equals(weighIn.day.toIso()) &
              row.id.equals(weighIn.id).not(),
        ))
        .go();
    await _db
        .into(_db.bodyWeights)
        .insertOnConflictUpdate(
          BodyWeightsCompanion.insert(
            id: weighIn.id,
            day: weighIn.day.toIso(),
            kilograms: weighIn.kilograms,
          ),
        );
  });

  /// Saves the weigh-ins of a backup; on a day that has one already the
  /// backup's wins.
  Future<void> restoreAll(Iterable<WeighIn> weighIns) =>
      _db.transaction(() async {
        for (final weighIn in weighIns) {
          await save(weighIn);
        }
      });

  Future<void> delete(String id) =>
      (_db.delete(_db.bodyWeights)..where((row) => row.id.equals(id))).go();

  Stream<void> changes() =>
      _db.tableUpdates(TableUpdateQuery.onAllTables([_db.bodyWeights]));
}

WeighIn _weighIn(BodyWeightRow row) => WeighIn(
  id: row.id,
  day: CalendarDay.parse(row.day),
  kilograms: row.kilograms,
  // A day's weight from the health store, copied to sync
  // (`HealthBodyStorage.syncWeight`).
  source: row.id.startsWith(healthWeighInId(''))
      ? WeighInSource.health
      : WeighInSource.typed,
);
