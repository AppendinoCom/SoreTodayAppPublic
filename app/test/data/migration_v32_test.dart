import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/coaching/day_note_repository.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../support/schema_v31.dart';

/// Schema 32: a coach's notes for the lifter's days
/// (docs/adr/0005-coach-features.md).
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  late AppDatabase db;

  setUp(() => db = databaseOfSchema31());
  tearDown(() => db.close());

  test('comes to the current schema without notes', () async {
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), db.schemaVersion);
    expect(db.schemaVersion, greaterThanOrEqualTo(32));
    final day = CalendarDay(2026, 12, 21);
    expect(await DayNoteRepository(db).between(day, day), isEmpty);
  });

  test('a pulled note is kept, and only the read mark goes up', () async {
    await db.customStatement(
      'INSERT INTO day_notes (id, day, body, author_id, author_name, '
      'written_at, updated_at) VALUES '
      "('n1', '2026-12-21', 'RIR 2 today', 'coach', 'Maya', "
      "'2026-12-21T07:00:00.000Z', '2026-12-21T07:00:00.000Z')",
    );
    await db.customStatement('DELETE FROM sync_outbox');
    final notes = DayNoteRepository(
      db,
      clock: () => DateTime.utc(2026, 12, 21, 9),
    );
    await notes.markRead('n1');
    final day = CalendarDay(2026, 12, 21);
    final note = (await notes.between(day, day)).single;
    expect(note.readAt, DateTime.utc(2026, 12, 21, 9));
    expect(note.authorName, 'Maya');
    final logged = await db
        .customSelect('SELECT collection, row_id FROM sync_outbox')
        .get();
    expect(
      logged.map(
        (r) => (r.read<String>('collection'), r.read<String>('row_id')),
      ),
      [('day_notes', 'n1')],
    );
  });
}
