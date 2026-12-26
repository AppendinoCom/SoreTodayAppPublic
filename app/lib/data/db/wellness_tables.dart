import 'package:drift/drift.dart';

/// One day of what the health store said about sleep and the body's
/// signals (schema 28, docs/WELLNESS.md §1.4). Device only for now: not in
/// the account sync or the backup until they take it.
@DataClassName('WellnessDayRow')
class WellnessDays extends Table {
  /// The day, `2026-12-13`.
  TextColumn get id => text()();

  /// The `WellnessDay` as JSON.
  TextColumn get document => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One morning check-in a day (schema 29, docs/WELLNESS.md §6.3): the
/// lifter's answers, kept apart from what the health store said so a late
/// re-read of the store never touches them. Device only for now.
@DataClassName('WellnessCheckInRow')
class WellnessCheckIns extends Table {
  /// The day the lifter woke up on, `2026-12-13`.
  TextColumn get id => text()();

  /// The `CheckIn` as JSON.
  TextColumn get document => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
