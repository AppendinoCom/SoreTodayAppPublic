import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

import '../support/schema_v30.dart';

const _rows = [
  'INSERT INTO workouts (id, started_at, program_id, cycle, week_number, '
      "day_id) VALUES ('w', '2026-12-14T09:00:00.000Z', 'p', 1, 1, 'd1')",
  'DELETE FROM sync_outbox',
];

/// Schema 31: a workout carries its Readiness mark
/// (docs/wellness/READINESS_PLAN.md §11.8).
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  late AppDatabase db;

  setUp(() => db = databaseOfSchema30(rows: _rows));
  tearDown(() => db.close());

  test('comes to the current schema', () async {
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), db.schemaVersion);
    expect(db.schemaVersion, greaterThanOrEqualTo(31));
  });

  test('a workout of before is an ordinary one', () async {
    final workout = await WorkoutRepository(db).find('w');
    expect(workout!.readiness, isNull);
  });

  test('the mark is kept and sent with the workout', () async {
    const mark = WorkoutReadiness(
      level: ReadinessEase.lighter,
      band: ReadinessBand.low,
      score: 28,
      removed: {
        's.press': [3],
      },
      patched: ['s.press'],
    );
    await WorkoutRepository(db).setReadiness('w', mark);
    final workout = await WorkoutRepository(db).find('w');
    expect(workout!.readiness!.toJson(), mark.toJson());
    final sent = await db
        .customSelect("SELECT row_id FROM sync_outbox WHERE row_id = 'w'")
        .get();
    expect(sent, hasLength(1));
  });
}
