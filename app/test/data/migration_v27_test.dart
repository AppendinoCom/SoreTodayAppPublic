import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/workout_repository.dart';

import '../support/schema_v26.dart';

const _rows = [
  'INSERT INTO workouts (id, started_at, program_id, cycle, week_number, '
      "day_id) VALUES ('w', '2026-12-01T09:00:00.000Z', 'p', 1, 1, 'd1')",
  'DELETE FROM sync_outbox',
];

/// Schema 27: a workout keeps the changes made to its program day for
/// that workout only.
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  late AppDatabase db;

  setUp(() => db = databaseOfSchema26(rows: _rows));
  tearDown(() => db.close());

  test('comes to the current schema', () async {
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), db.schemaVersion);
    expect(db.schemaVersion, greaterThanOrEqualTo(27));
  });

  test('a workout of before has no changes of its own', () async {
    final workout = await WorkoutRepository(db).find('w');
    expect(workout!.slotPatches, isEmpty);
  });

  test('changes are kept and sent with the workout', () async {
    await WorkoutRepository(db).setSlotPatches('w', {
      's.press': {'restNote': '2 min'},
    });
    final workout = await WorkoutRepository(db).find('w');
    expect(workout!.slotPatches['s.press'], {'restNote': '2 min'});
    final sent = await db
        .customSelect("SELECT row_id FROM sync_outbox WHERE row_id = 'w'")
        .get();
    expect(sent, hasLength(1));
  });
}
