import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/week_plan/calendar_day.dart';
import '../../domain/wellness/check_in.dart';
import '../db/app_database.dart';
import '../providers.dart';

final checkInRepositoryProvider = Provider(
  (ref) => CheckInRepository(ref.watch(databaseProvider)),
);

/// The morning check-ins kept on this phone (`wellness_check_ins`), one
/// per day (docs/WELLNESS.md §6.3). Health data: nothing of it is logged.
class CheckInRepository {
  CheckInRepository(this._db);

  final AppDatabase _db;

  /// Every stored check-in, oldest first.
  Future<List<CheckIn>> all() async => [
    for (final row in await (_db.select(
      _db.wellnessCheckIns,
    )..orderBy([(c) => OrderingTerm.asc(c.id)])).get())
      ?_checkIn(row),
  ];

  /// Whether the stored check-ins changed; for whoever shows them.
  Stream<void> changes() =>
      _db.tableUpdates(TableUpdateQuery.onAllTables([_db.wellnessCheckIns]));

  /// The check-in of [day]; `null` without one.
  Future<CheckIn?> forDay(CalendarDay day) async {
    final row = await (_db.select(
      _db.wellnessCheckIns,
    )..where((c) => c.id.equals(day.toIso()))).getSingleOrNull();
    return row == null ? null : _checkIn(row);
  }

  /// Keeps [checkIn] as the one of its day, in place of any before.
  Future<void> save(CheckIn checkIn) => _db
      .into(_db.wellnessCheckIns)
      .insertOnConflictUpdate(
        WellnessCheckInsCompanion.insert(
          id: checkIn.day.toIso(),
          document: jsonEncode(checkIn.toJson()),
          updatedAt: checkIn.answeredAt.toUtc(),
        ),
      );

  /// Puts the check-ins of a backup in: each overwrites the stored one of
  /// the same day, other days stay.
  Future<void> restoreAll(Iterable<CheckIn> checkIns) async {
    for (final checkIn in checkIns) {
      await save(checkIn);
    }
  }

  /// Deletes every stored check-in.
  Future<void> deleteAll() => _db.delete(_db.wellnessCheckIns).go();

  /// The stored check-in; `null` for a row that is not one.
  CheckIn? _checkIn(WellnessCheckInRow row) {
    final day = CalendarDay.tryParse(row.id);
    final Object? json;
    try {
      json = jsonDecode(row.document);
    } on FormatException {
      return null;
    }
    if (day == null || json is! Map<String, Object?>) return null;
    return CheckIn.fromJson(day, json);
  }
}
