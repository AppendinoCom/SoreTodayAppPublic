import 'package:drift/drift.dart';

/// A coach's note for one calendar day of the lifter, or for one planned
/// session of that day (docs/adr/0005-coach-features.md). Synced; only the
/// coach writes it, on the server. The device sets [readAt] and nothing
/// else; the server keeps the rest as the coach wrote it.
@DataClassName('DayNoteRow')
class DayNotes extends Table {
  TextColumn get id => text()();

  /// `2026-12-21`.
  TextColumn get day => text()();

  /// The planned session of [day] the note is about; `null` for the day.
  TextColumn get plannedSessionId => text().nullable()();
  TextColumn get body => text()();

  /// The coach's user id and their name when they wrote it.
  TextColumn get authorId => text()();
  TextColumn get authorName => text().nullable()();
  DateTimeColumn get writtenAt => dateTime()();

  /// When the lifter marked the note read; a new text clears it.
  DateTimeColumn get readAt => dateTime().nullable()();

  /// When the server last wrote the row.
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
