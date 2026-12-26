import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/workout_exercise_notes.dart';
import 'package:soretoday/domain/notes/note_order.dart';

import '../support/schema_v23.dart';
import '../support/schema_v24.dart';

const _rows = [
  'INSERT INTO exercise_notes (id, exercise_id, body, created_at) VALUES '
      "('n1', 'press', 'older', '2026-11-01T09:00:00.000Z'), "
      "('n2', 'press', 'newer', '2026-11-02T09:00:00.000Z')",
  'DELETE FROM sync_outbox',
];

/// Schema 25: the lifter's order of an exercise's notes. Run from 24, and
/// from 23 through the imported workouts (24).
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  for (final (from, open) in [
    (24, () => databaseOfSchema24(rows: _rows)),
    (23, () => databaseOfSchema23(rows: _rows)),
  ]) {
    group('from $from', () => _upgrade(open));
  }
}

void _upgrade(AppDatabase Function() open) {
  late AppDatabase db;

  setUp(() => db = open());
  tearDown(() => db.close());

  test('comes to the current schema', () async {
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), db.schemaVersion);
    expect(db.schemaVersion, greaterThanOrEqualTo(25));
  });

  test(
    '25: old notes keep their order, newest first, sending nothing',
    () async {
      final notes = (await WorkoutExerciseNotes(db).of({'press'}))['press']!;
      expect([for (final n in notes) n.text], ['newer', 'older']);
      expect(notes.every((n) => n.sortOrder == null), isTrue);
      final sent = await db
          .customSelect('SELECT row_id FROM sync_outbox')
          .get();
      expect(sent, isEmpty);
    },
  );

  test('25: a new order is stored and sent', () async {
    final stored = (await WorkoutExerciseNotes(db).of({'press'}))['press']!;
    await ExerciseRepository(db)
        .placeNotes(notesToPlace(movedNote(stored, 1, 0), stored));
    final notes = (await WorkoutExerciseNotes(db).of({'press'}))['press']!;
    expect(
      [for (final n in notes) (n.text, n.sortOrder)],
      [('older', 0), ('newer', 1)],
    );
    final sent = await db.customSelect('SELECT row_id FROM sync_outbox').get();
    expect(sent, hasLength(2));
  });

  test('25: placing a note with an id of another form keeps one row', () async {
    final stored = (await WorkoutExerciseNotes(db).of({'press'}))['press']!;
    await ExerciseRepository(db).placeNotes([stored.last.placedAt(0)]);
    final rows = await db.customSelect('SELECT id FROM exercise_notes').get();
    expect(rows, hasLength(2));
  });
}
