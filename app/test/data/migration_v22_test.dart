import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/data/workout_session_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';

import '../support/schema_v20.dart';
import '../support/schema_v21.dart';

const _rows = [
  'INSERT INTO workouts (id, started_at, completed_at) VALUES '
      "('w', '2026-12-01T09:00:00.000Z', NULL)",
  'INSERT INTO workout_exercises (id, workout_id, position, '
      "exercise_id, slot_id, skipped) VALUES ('we', 'w', 0, 'bench', 's1', 0)",
  'INSERT INTO logged_sets (id, workout_exercise_id, type, set_index, '
      "weight, reps, logged_at) VALUES ('s', 'we', 'working', 0, "
      "80, 8, '2026-12-01T09:10:00.000Z')",
  'DELETE FROM sync_outbox',
];

/// Schema 22: a workout exercise remembers the sets taken out of it.
/// Run from 21, and from 20 through the completion mark (21).
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  for (final (from, open) in [
    (21, () => databaseOfSchema21(rows: _rows)),
    (20, () => databaseOfSchema20(rows: _rows)),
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
    expect(db.schemaVersion, greaterThanOrEqualTo(22));
  });

  test('22: old exercises have no sets taken out', () async {
    final bench = (await WorkoutRepository(db).find('w'))!.exercises.single;
    expect(bench.removedSets, isEmpty);
    expect(bench.sets.single.weight, 80);
  });

  test('22: sets taken out are stored and sent with the exercise', () async {
    await WorkoutSessionRepository(db).setRemovedSets(
      'w',
      exerciseId: 'bench',
      slotId: 's1',
      removedSets: {
        SetType.working: [1],
      },
    );
    final bench = (await WorkoutRepository(db).find('w'))!.exercises.single;
    expect(bench.removedSets, {
      SetType.working: [1],
    });
    final sent = await db
        .customSelect("SELECT row_id FROM sync_outbox WHERE row_id = 'we'")
        .get();
    expect(sent, hasLength(1));
  });
}
