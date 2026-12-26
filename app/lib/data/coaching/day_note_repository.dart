import 'package:drift/drift.dart';

import '../../domain/coaching/day_note.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../db/app_database.dart';

/// The coach's notes for the lifter's days, as the last sync brought them.
/// The device writes nothing but the read mark; the server keeps the rest.
class DayNoteRepository {
  DayNoteRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// The notes from [from] to [to], both included, oldest first.
  Future<List<DayNote>> between(CalendarDay from, CalendarDay to) async {
    final rows = _db.select(_db.dayNotes)
      ..where(
        (row) =>
            row.day.isBiggerOrEqualValue(from.toIso()) &
            row.day.isSmallerOrEqualValue(to.toIso()),
      )
      ..orderBy([(row) => OrderingTerm.asc(row.writtenAt)]);
    return [for (final row in await rows.get()) _note(row)];
  }

  /// Marks the note read now; the next sync tells the coach.
  Future<void> markRead(String id) =>
      (_db.update(_db.dayNotes)
            ..where((row) => row.id.equals(id) & row.readAt.isNull()))
          .write(DayNotesCompanion(readAt: Value(_clock().toUtc())));

  DayNote _note(DayNoteRow row) => DayNote(
    id: row.id,
    day: CalendarDay.parse(row.day),
    body: row.body,
    plannedSessionId: row.plannedSessionId,
    authorName: row.authorName,
    writtenAt: row.writtenAt,
    readAt: row.readAt,
  );
}
