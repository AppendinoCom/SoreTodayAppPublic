import 'package:drift/drift.dart';

import '../../domain/health/health_body.dart';
import '../db/app_database.dart';

/// The device's copy of the body samples read from the health store.
class HealthBodyRepository {
  HealthBodyRepository(this._db);

  final AppDatabase _db;

  /// Every sample, oldest first.
  Future<List<HealthBodySample>> all() async {
    final rows = _db.select(_db.healthBodySamples)
      ..orderBy([(row) => OrderingTerm.asc(row.at)]);
    return [for (final row in await rows.get()) ?_sample(row)];
  }

  /// The ids of the samples measured at [from] or later.
  Future<Set<String>> idsSince(DateTime from) async {
    final rows = _db.select(_db.healthBodySamples)
      ..where((row) => row.at.isBiggerOrEqualValue(from.toUtc()));
    return {for (final row in await rows.get()) row.sampleId};
  }

  /// Saves what [plan] keeps and drops what it removes, in one go.
  Future<void> apply(BodyImportPlan plan) => _db.transaction(() async {
    if (plan.remove.isNotEmpty) {
      await (_db.delete(
        _db.healthBodySamples,
      )..where((row) => row.sampleId.isIn(plan.remove))).go();
    }
    await _db.batch((batch) {
      batch.insertAllOnConflictUpdate(_db.healthBodySamples, [
        for (final sample in plan.keep)
          HealthBodySamplesCompanion.insert(
            sampleId: sample.sampleId,
            metric: sample.metric.name,
            at: sample.at.toUtc(),
            value: sample.value,
            source: Value(sample.source),
          ),
      ]);
    });
  });

  /// Forgets every sample (the lifter stopped reading the store).
  Future<void> clear() => _db.delete(_db.healthBodySamples).go();

  Stream<void> changes() =>
      _db.tableUpdates(TableUpdateQuery.onAllTables([_db.healthBodySamples]));
}

HealthBodySample? _sample(HealthBodySampleRow row) {
  final metric = HealthBodyMetric.values.asNameMap()[row.metric];
  if (metric == null) return null;
  return HealthBodySample(
    sampleId: row.sampleId,
    metric: metric,
    at: row.at,
    value: row.value,
    source: row.source,
  );
}
