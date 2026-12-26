import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/wellness/score_snapshot.dart';
import '../../domain/wellness/wellness_day.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../db/app_database.dart';
import '../providers.dart';

final wellnessRepositoryProvider = Provider(
  (ref) => WellnessRepository(ref.watch(databaseProvider)),
);

/// The wellness days kept on this phone (`wellness_days`), one per day.
class WellnessRepository {
  WellnessRepository(this._db);

  final AppDatabase _db;

  /// Every day the health store said something of, oldest first; a day
  /// that holds only its snapshot is not one.
  Future<List<WellnessDay>> all() async => _days(
    await (_db.select(
      _db.wellnessDays,
    )..orderBy([(d) => OrderingTerm.asc(d.id)])).get(),
  );

  /// Whether the stored days changed; for whoever shows them.
  Stream<void> changes() =>
      _db.tableUpdates(TableUpdateQuery.onAllTables([_db.wellnessDays]));

  Future<WellnessDay?> find(CalendarDay day) async {
    final row = await (_db.select(
      _db.wellnessDays,
    )..where((d) => d.id.equals(day.toIso()))).getSingleOrNull();
    return row == null ? null : _day(row);
  }

  /// Writes [day] when it has something to keep (a main sleep or a signal)
  /// and differs from what is stored; `true` when it was written. A day
  /// read empty never blanks one that is stored. The stored score snapshot
  /// stays until [writeSnapshot] replaces it.
  Future<bool> put(WellnessDay day, DateTime now) async {
    if (!day.hasData) return false;
    final values = jsonEncode(day.toJson());
    final stored = await _document(day.day);
    final storedDay = stored == null
        ? null
        : WellnessDay.fromJson(day.day, stored);
    if (storedDay != null && jsonEncode(storedDay.toJson()) == values) {
      return false;
    }
    await _write(day.day, {
      ...day.toJson(),
      scoresKey: ?stored?[scoresKey],
    }, now);
    return true;
  }

  /// Puts [scores], the numbers this device worked out for [day], in its
  /// document, with the moment they changed. A day the store said nothing
  /// of gets a document with them alone.
  Future<void> writeSnapshot(
    CalendarDay day,
    Map<String, Object?> scores,
    DateTime now,
  ) async {
    final stored = await _document(day);
    await _write(day, {
      ...?stored,
      scoresKey: {...scores, snapshotAtKey: now.toUtc().toIso8601String()},
    }, now);
  }

  /// The snapshot of every stored day, as stored; `null` for a day
  /// without one.
  Future<Map<CalendarDay, Object?>> snapshots() async => {
    for (final row in await _db.select(_db.wellnessDays).get())
      ?CalendarDay.tryParse(row.id): _decode(row.document)?[scoresKey],
  };

  Future<Map<String, Object?>?> _document(CalendarDay day) async {
    final row = await (_db.select(
      _db.wellnessDays,
    )..where((d) => d.id.equals(day.toIso()))).getSingleOrNull();
    return row == null ? null : _decode(row.document);
  }

  Future<void> _write(
    CalendarDay day,
    Map<String, Object?> document,
    DateTime now,
  ) => _db
      .into(_db.wellnessDays)
      .insertOnConflictUpdate(
        WellnessDaysCompanion.insert(
          id: day.toIso(),
          document: jsonEncode(document),
          updatedAt: now.toUtc(),
        ),
      );

  /// Puts the days of a backup in: each overwrites the stored day of the
  /// same date, other days stay. Days with nothing to keep are left out.
  Future<void> restoreAll(Iterable<WellnessDay> days, DateTime at) async {
    for (final day in days) {
      await put(day, at);
    }
  }

  /// Deletes every stored day.
  Future<void> deleteAll() => _db.delete(_db.wellnessDays).go();

  List<WellnessDay> _days(List<WellnessDayRow> rows) => [
    for (final row in rows)
      if (_day(row) case final day? when day.hasData) day,
  ];

  /// The stored day; `null` for a row that is not one (a broken document).
  WellnessDay? _day(WellnessDayRow row) {
    final day = CalendarDay.tryParse(row.id);
    final json = _decode(row.document);
    if (day == null || json == null) return null;
    return WellnessDay.fromJson(day, json);
  }

  static Map<String, Object?>? _decode(String document) {
    try {
      return switch (jsonDecode(document)) {
        final Map<String, Object?> json => json,
        _ => null,
      };
    } on FormatException {
      return null;
    }
  }
}
