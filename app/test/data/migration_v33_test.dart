import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/workout_repository.dart';

import '../support/schema_v32.dart';

/// Schema 33: the lifter's note on a whole workout.
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  late AppDatabase db;

  setUp(
    () => db = databaseOfSchema32(
      rows: [
        "INSERT INTO workouts (id, started_at, completed_at) VALUES ('w', "
            "'2026-12-20T08:00:00.000Z', '2026-12-20T09:00:00.000Z')",
      ],
    ),
  );
  tearDown(() => db.close());

  test('an old workout comes over without a note', () async {
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), db.schemaVersion);
    final workout = (await db.select(db.workouts).getSingle());
    expect(workout.note, isNull);
  });

  test('a note is kept, trimmed, sent, and blank takes it off', () async {
    await db.customStatement('DELETE FROM sync_outbox');
    final workouts = WorkoutRepository(db);
    await workouts.setNote('w', '  Grip gave out first  ');
    expect(
      (await db.select(db.workouts).getSingle()).note,
      'Grip gave out first',
    );
    final sent = await db
        .customSelect('SELECT collection, row_id FROM sync_outbox')
        .get();
    expect(
      sent.map((r) => (r.read<String>('collection'), r.read<String>('row_id'))),
      [('workouts', 'w')],
    );
    await workouts.setNote('w', '   ');
    expect((await db.select(db.workouts).getSingle()).note, isNull);
  });
}
