import 'package:drift/drift.dart';

/// The lifter's standing week: one row per weekday that has a routine.
@DataClassName('WeekPlanDayRow')
class WeekPlanDays extends Table {
  /// 1 is Monday, 7 is Sunday.
  IntColumn get weekday => integer()();

  /// The routine trained that day; no foreign key, the routine may go and
  /// the day then reads as a rest day.
  TextColumn get routineId => text()();

  @override
  Set<Column<Object>> get primaryKey => {weekday};
}

/// A workout moved to another day of the same week without changing the
/// standing week. Days are written `2026-12-05`.
@DataClassName('DayMoveRow')
class DayMoves extends Table {
  TextColumn get id => text()();
  TextColumn get fromDay => text()();
  TextColumn get toDay => text()();

  /// Moves of a week apply in the order they were made.
  DateTimeColumn get movedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The lifter's weigh-ins, at most one per day, in kilograms.
@DataClassName('BodyWeightRow')
class BodyWeights extends Table {
  TextColumn get id => text()();

  /// `2026-12-05`.
  TextColumn get day => text().unique()();
  RealColumn get kilograms => real()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The items of the holistic week plan: lifting, cardio and rest days on
/// calendar days. Synced as `planned_sessions`; everything but the day,
/// kind and order is in [document] (`PlannedSession.toDocument`).
@DataClassName('PlannedSessionRow')
class PlannedSessions extends Table {
  TextColumn get id => text()();

  /// `2026-12-05`.
  TextColumn get day => text()();

  /// `strength`, `cardio` or `rest`.
  TextColumn get kind => text()();

  /// Place among the items of its day, from 0.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// JSON object of the item's details.
  TextColumn get document => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
