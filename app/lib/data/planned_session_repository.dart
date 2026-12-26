import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/week_plan/calendar_day.dart';
import '../domain/week_planner/activity_series.dart';
import '../domain/week_planner/planned_session.dart';
import 'db/app_database.dart';

/// The items of the lifter's planned weeks, series laid out week by week
/// (`activity_series.dart`).
class PlannedSessionRepository {
  PlannedSessionRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// The items of the week of [anyDay], by day and order.
  Future<List<PlannedSession>> week(CalendarDay anyDay) {
    final days = anyDay.week;
    return between(days.first, days.last);
  }

  /// The items from [from] to [to], both included, by day and order; a
  /// series counts with each of its weeks there.
  Future<List<PlannedSession>> between(CalendarDay from, CalendarDay to) async {
    final days = [
      for (var day = from; !day.isAfter(to); day = day.addDays(1)) day.toIso(),
    ];
    final rows = _db.select(_db.plannedSessions)
      ..where((row) => row.day.isIn(days));
    final stored = [for (final row in await rows.get()) ?_session(row)];
    final laid = withSeries(
      stored,
      templates: await templates(),
      changedIds: await _changedIds(),
      from: from,
      to: to,
    );
    return laid..sort(_byDayAndOrder);
  }

  /// Every series template kept.
  Future<List<PlannedSession>> templates() async {
    final rows = _db.select(_db.plannedSessions)
      ..where((row) => row.document.like('%"repeat":%'));
    return [
      for (final row in await rows.get())
        if (_session(row) case final s? when s.isSeries) s,
    ];
  }

  /// The ids of every week of a series kept as a row of its own.
  Future<Set<String>> _changedIds() async {
    final rows = _db.select(_db.plannedSessions)
      ..where((row) => row.document.like('%"seriesId":%'));
    return {for (final row in await rows.get()) row.id};
  }

  /// Every item kept, for a backup.
  Future<List<PlannedSessionRow>> allRows() =>
      _db.select(_db.plannedSessions).get();

  /// The week of [from] from that day on becomes [sessions]; the days
  /// before it stay as they are. Series templates stay, and a week of a
  /// series as its template has it needs no row.
  Future<void> replaceFrom(CalendarDay from, List<PlannedSession> sessions) =>
      _db.transaction(() async {
        final days = [
          for (final day in from.week)
            if (!day.isBefore(from)) day.toIso(),
        ];
        final inDays = await (_db.select(
          _db.plannedSessions,
        )..where((row) => row.day.isIn(days))).get();
        final created = {for (final row in inDays) row.id: row.createdAt};
        final gone = [
          for (final row in inDays)
            if (!(_session(row)?.isSeries ?? false)) row.id,
        ];
        await (_db.delete(
          _db.plannedSessions,
        )..where((row) => row.id.isIn(gone))).go();
        for (final session in sessions) {
          if (session.generated || session.isSeries) continue;
          await _write(session, createdAt: created[session.id]);
        }
      });

  /// Keeps [session], replacing the item of its id.
  Future<void> save(PlannedSession session) async {
    final stored = await (_db.select(
      _db.plannedSessions,
    )..where((row) => row.id.equals(session.id))).getSingleOrNull();
    await _write(session, createdAt: stored?.createdAt);
  }

  Future<void> delete(String id) =>
      (_db.delete(_db.plannedSessions)..where((row) => row.id.equals(id))).go();

  /// The template [id] of a series, as stored; `null` when there is none.
  Future<PlannedSession?> template(String id) async {
    final row = await (_db.select(
      _db.plannedSessions,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    return row == null ? null : _session(row);
  }

  /// Ends the series [templateId] before [day]: its weeks from [day] on
  /// go, those changed on their own too. A series that starts on [day]
  /// or later goes altogether.
  Future<void> endSeries(String templateId, CalendarDay day) =>
      _db.transaction(() async {
        final stored = await template(templateId);
        if (stored == null) return;
        final ended = endedBefore(stored, day);
        if (ended == null) {
          await delete(templateId);
        } else {
          await save(ended);
        }
        final changed = await (_db.select(
          _db.plannedSessions,
        )..where((row) => row.id.like('$templateId@%'))).get();
        for (final row in changed) {
          final on = occurrenceDay(row.id);
          if (on != null && !on.isBefore(day)) await delete(row.id);
        }
      });

  /// Puts a backup's items back, by id.
  Future<void> restoreAll(Iterable<PlannedSessionRow> rows) async {
    for (final row in rows) {
      await _db.into(_db.plannedSessions).insertOnConflictUpdate(row);
    }
  }

  /// Fires whenever an item changes.
  Stream<void> changes() =>
      _db.tableUpdates(TableUpdateQuery.onTable(_db.plannedSessions));

  Future<void> _write(PlannedSession session, {DateTime? createdAt}) {
    final now = _clock();
    return _db
        .into(_db.plannedSessions)
        .insertOnConflictUpdate(
          PlannedSessionsCompanion.insert(
            id: session.id,
            day: session.day.toIso(),
            kind: session.kind.name,
            sortOrder: Value(session.order),
            document: jsonEncode(session.toDocument()),
            createdAt: createdAt ?? now,
            updatedAt: now,
          ),
        );
  }
}

int _byDayAndOrder(PlannedSession a, PlannedSession b) {
  final byDay = a.day.compareTo(b.day);
  if (byDay != 0) return byDay;
  final byOrder = a.order.compareTo(b.order);
  return byOrder != 0 ? byOrder : a.id.compareTo(b.id);
}

/// The item of [row]; `null` when its kind is not known to this version.
PlannedSession? _session(PlannedSessionRow row) {
  final kind = PlannedKind.ofName(row.kind);
  if (kind == null) return null;
  final document = jsonDecode(row.document);
  return PlannedSession.fromRow(
    id: row.id,
    day: CalendarDay.parse(row.day),
    kind: kind,
    order: row.sortOrder,
    document: document is Map<String, Object?> ? document : const {},
  );
}
