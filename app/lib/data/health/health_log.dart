import 'package:drift/drift.dart';

import '../db/app_database.dart';

/// What the health log records.
enum HealthRecordKind {
  /// The integration is on since `at`; one row, ref `on`.
  enabled,
  workoutWritten,
  weightWritten,
  bodyFatWritten,

  /// A weight sample of the store, imported or passed over; never again.
  weightSeen,

  /// A workout of the store, imported or passed over; never again.
  workoutSeen,

  /// A workout of this app that came from the store; its ref is the
  /// workout's id.
  workoutImported,

  /// The body (weight, body fat, lean mass) is read from the store since
  /// `at`; one row, ref `on`. Set by the Body page's "Use Apple Health"
  /// and by the Settings switch.
  bodyReading,

  /// When the body was last read from the store; one row, ref `on`.
  bodyImported,

  /// When the store last answered a read of the body, with new samples or
  /// none; one row, ref `on`. The Body page's "Last read" line.
  bodyChecked,

  /// The lifter was asked for the sleep and heart data of Wellness; one
  /// row, ref `on`. Apple Health never says what was granted, so asking is
  /// all this can know.
  wellnessAccess,

  /// The wellness days were read back in full after access was given; one
  /// row, ref `on`. From then on only the last days are read again.
  wellnessBackfilled,

  /// The integration was turned on asking for reads only, in Wellness
  /// focus (docs/APP_FOCUS.md decision 7); one row, ref `on`. Nothing is
  /// written until the writes are asked for, once, when there is first
  /// something to write; then the row goes.
  readOnly,
}

/// The device's log of the health store: whether the integration is on and
/// what has gone to or come from the store.
class HealthLog {
  HealthLog(this._db);

  final AppDatabase _db;

  /// Since when the integration is on; `null` while it is off.
  Future<DateTime?> enabledSince() async {
    final row =
        await (_db.select(_db.healthRecords)..where(
              (r) =>
                  r.kind.equals(HealthRecordKind.enabled.name) &
                  r.ref.equals('on'),
            ))
            .getSingleOrNull();
    return row?.at;
  }

  Future<void> enable(DateTime at) => mark(HealthRecordKind.enabled, 'on', at);

  Future<void> disable() => forget(HealthRecordKind.enabled);

  /// When [kind]'s single row (ref `on`) was marked; `null` without one.
  Future<DateTime?> since(HealthRecordKind kind) async {
    final row =
        await (_db.select(_db.healthRecords)
              ..where((r) => r.kind.equals(kind.name) & r.ref.equals('on')))
            .getSingleOrNull();
    return row?.at;
  }

  /// Drops every row of [kind].
  Future<void> forget(HealthRecordKind kind) => (_db.delete(
    _db.healthRecords,
  )..where((r) => r.kind.equals(kind.name))).go();

  /// The refs of [kind] in the log.
  Future<Set<String>> refs(HealthRecordKind kind) async => {
    for (final row in await (_db.select(
      _db.healthRecords,
    )..where((r) => r.kind.equals(kind.name))).get())
      row.ref,
  };

  Future<void> mark(HealthRecordKind kind, String ref, DateTime at) => _db
      .into(_db.healthRecords)
      .insertOnConflictUpdate(
        HealthRecordsCompanion.insert(
          kind: kind.name,
          ref: ref,
          at: at.toUtc(),
        ),
      );

  /// Whether the switch moved; for whoever shows it.
  Stream<void> changes() =>
      _db.tableUpdates(TableUpdateQuery.onAllTables([_db.healthRecords]));
}
