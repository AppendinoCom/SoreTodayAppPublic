import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/sync/sync_store.dart';
import 'package:soretoday/data/sync/table_specs.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';

import '../../support/schema_v2.dart';

/// One row in every table a lifter's data lives in, as schema 11 holds it.
const _rows = [
  "INSERT INTO exercises VALUES ('press', 'Press', '[\"Chest\"]', '[]', "
      "'[]', NULL, NULL, '[]', NULL, 0, 0, 'program', NULL, '[]')",
  "INSERT INTO gyms VALUES ('g', 'Home', '[\"barbell\"]', 0, NULL)",
  "INSERT INTO app_settings VALUES ('weightUnit', '\"kg\"')",
  "INSERT INTO programs VALUES ('p', 'P', '{}', '{}')",
  "INSERT INTO program_runs VALUES ('p', 1, 1, '2026-01-05T10:00:00.000Z', "
      'NULL, NULL, NULL, NULL)',
  "INSERT INTO slot_changes VALUES ('c', 'p', 's1', 1, 1, 'd1', NULL, NULL)",
  "INSERT INTO routines VALUES ('r', 'R', '{}', 0, "
      "'2026-01-05T10:00:00.000Z', '2026-01-05T10:00:00.000Z')",
  "INSERT INTO workouts VALUES ('w', '2026-01-05T10:00:00.000Z', NULL, "
      "'p', 1, 1, 'd1', NULL, NULL, NULL)",
  "INSERT INTO workout_exercises VALUES ('w.1', 'w', 0, 'press', 's1', 0, "
      'NULL)',
  "INSERT INTO logged_sets VALUES ('w.1.1', 'w.1', 'working', 0, 50, NULL, "
      "8, 1, NULL, '2026-01-05T10:05:00.000Z', NULL, NULL)",
  "INSERT INTO exercise_notes VALUES ('n', 'press', 'Slow', "
      "'2026-01-05T10:00:00.000Z', NULL, NULL, NULL, NULL, NULL)",
  "INSERT INTO progress_resets VALUES ('press', '2026-01-05T10:00:00.000Z')",
  "INSERT INTO week_plan_days VALUES (1, 'r')",
  "INSERT INTO day_moves VALUES ('m', '2026-01-05', '2026-01-06', "
      "'2026-01-05T10:00:00.000Z')",
  "INSERT INTO body_weights VALUES ('bw', '2026-01-05', 80.5)",
];

/// Synced tables that did not exist at schema 11, so hold no fixture row.
const _addedAfter11 = {
  'body_measurements',
  'routine_folders',
  'planned_sessions',
  'wellness_days',
  'wellness_check_ins',
  'day_notes',
};

void main() {
  late AppDatabase db;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = databaseOfSchema11(rows: _rows);
  });
  tearDown(() => db.close());

  test('schema 11 comes to the current schema without losing a row', () async {
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), db.schemaVersion);
    for (final spec in syncTableSpecs) {
      if (_addedAfter11.contains(spec.table)) continue;
      final count = await db
          .customSelect('SELECT COUNT(*) AS n FROM ${spec.table}')
          .getSingle();
      expect(count.read<int>('n'), 1, reason: spec.table);
    }
    // Schema 16: a set from before has no cardio details.
    final set = await db
        .customSelect('SELECT cardio FROM logged_sets')
        .getSingle();
    expect(set.read<String?>('cardio'), isNull);
  });

  test('what was there before is not logged as changed; what changes '
      'after is', () async {
    final store = SyncStore(db);
    expect(await store.outbox(), isEmpty);
    expect(await db.select(db.syncAccounts).get(), isEmpty);

    await GymRepository(db).save(const Gym(id: 'g', name: 'Garage'));
    await (db.delete(db.workouts)..where((w) => w.id.equals('w'))).go();
    final keys = {
      for (final entry in await store.outbox())
        (entry.collection, entry.id, entry.parentId),
    };
    expect(keys, {
      (SyncCollection.gyms, 'g', null),
      (SyncCollection.workouts, 'w', null),
      // Taken along by the workout, each knowing where it hung.
      (SyncCollection.workoutExercises, 'w.1', 'w'),
      (SyncCollection.loggedSets, 'w.1.1', 'w.1'),
    });
  });
}
