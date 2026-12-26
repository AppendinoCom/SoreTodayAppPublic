import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/week_plan/calendar_day.dart';
import '../domain/week_plan/week_plan.dart';
import 'db/app_database.dart';

/// The lifter's standing week and the workouts they moved this week.
class WeekPlanRepository {
  WeekPlanRepository(this._db);

  final AppDatabase _db;

  Future<WeekPlan> plan() async => WeekPlan({
    for (final row in await _db.select(_db.weekPlanDays).get())
      row.weekday: row.routineId,
  });

  /// Puts [routineId] on [weekday]; `null` makes it a rest day.
  Future<void> setDay(int weekday, String? routineId) async {
    if (routineId == null) {
      await (_db.delete(
        _db.weekPlanDays,
      )..where((row) => row.weekday.equals(weekday))).go();
      return;
    }
    await _db
        .into(_db.weekPlanDays)
        .insertOnConflictUpdate(
          WeekPlanDaysCompanion.insert(
            weekday: Value(weekday),
            routineId: routineId,
          ),
        );
  }

  /// Replaces the whole standing week.
  Future<void> savePlan(WeekPlan plan) => _db.transaction(() async {
    await _db.delete(_db.weekPlanDays).go();
    for (final MapEntry(key: weekday, value: routineId)
        in plan.routineByWeekday.entries) {
      await setDay(weekday, routineId);
    }
  });

  /// Every move kept, in the order they were made.
  Future<List<DayMove>> moves() async {
    final rows = _db.select(_db.dayMoves)
      ..orderBy([
        (row) => OrderingTerm.asc(row.movedAt),
        (row) => OrderingTerm.asc(row.id),
      ]);
    return [for (final row in await rows.get()) _move(row)];
  }

  /// Keeps [move] and forgets the moves of weeks that are over.
  Future<void> addMove(DayMove move) => _db.transaction(() async {
    await forgetMovesBefore(move.weekStart);
    await _insertMove(move);
  });

  /// Takes back [move]: the one kept with its days and moment.
  Future<void> removeMove(DayMove move) async {
    final rows =
        await (_db.select(_db.dayMoves)..where(
              (row) =>
                  row.fromDay.equals(move.from.toIso()) &
                  row.toDay.equals(move.to.toIso()),
            ))
            .get();
    final at = move.movedAt.toUtc();
    final ids = [
      for (final row in rows)
        if (row.movedAt.toUtc().difference(at).inSeconds.abs() < 1) row.id,
    ];
    await (_db.delete(_db.dayMoves)..where((row) => row.id.isIn(ids))).go();
  }

  /// Forgets the moves of the week that starts on [weekStart].
  Future<void> clearWeek(CalendarDay weekStart) async {
    final days = [for (final day in weekStart.week) day.toIso()];
    await (_db.delete(
      _db.dayMoves,
    )..where((row) => row.fromDay.isIn(days) | row.toDay.isIn(days))).go();
  }

  /// Forgets the moves of the weeks before the one starting on [weekStart].
  Future<void> forgetMovesBefore(CalendarDay weekStart) async {
    final stale = [
      for (final row in await _db.select(_db.dayMoves).get())
        if (CalendarDay.parse(row.fromDay).isBefore(weekStart)) row.id,
    ];
    if (stale.isEmpty) return;
    await (_db.delete(_db.dayMoves)..where((row) => row.id.isIn(stale))).go();
  }

  /// Puts a backup's week back: its plan replaces the standing week, its
  /// moves join the ones kept (the same move twice is kept once).
  Future<void> restore(WeekPlan plan, List<DayMove> moves) =>
      _db.transaction(() async {
        if (!plan.isEmpty) await savePlan(plan);
        final known = {for (final move in await this.moves()) _key(move)};
        for (final move in moves) {
          if (known.add(_key(move))) await _insertMove(move);
        }
      });

  /// The days within [from] to [to] (both included) on which a workout was
  /// started, by the device's calendar.
  Future<Set<CalendarDay>> trainedDays(CalendarDay from, CalendarDay to) async {
    final start = from.at(0, 0).toUtc();
    final end = to.addDays(1).at(0, 0).toUtc();
    final rows =
        await (_db.selectOnly(_db.workouts)
              ..addColumns([_db.workouts.startedAt])
              ..where(
                _db.workouts.startedAt.isBiggerOrEqualValue(start) &
                    _db.workouts.startedAt.isSmallerThanValue(end),
              ))
            .get();
    return {
      for (final row in rows) CalendarDay.of(row.read(_db.workouts.startedAt)!),
    };
  }

  /// Fires when the week, a move, a routine or a workout changes.
  Stream<void> changes() => _db.tableUpdates(
    TableUpdateQuery.onAllTables([
      _db.weekPlanDays,
      _db.dayMoves,
      _db.routines,
      _db.workouts,
    ]),
  );

  Future<void> _insertMove(DayMove move) => _db
      .into(_db.dayMoves)
      .insert(
        DayMovesCompanion.insert(
          id: 'move-${const Uuid().v7()}',
          fromDay: move.from.toIso(),
          toDay: move.to.toIso(),
          movedAt: move.movedAt.toUtc(),
        ),
      );
}

String _key(DayMove move) =>
    '${move.from}>${move.to}@${move.movedAt.toUtc().toIso8601String()}';

DayMove _move(DayMoveRow row) => DayMove(
  from: CalendarDay.parse(row.fromDay),
  to: CalendarDay.parse(row.toDay),
  movedAt: row.movedAt,
);
