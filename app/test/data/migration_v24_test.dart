import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/workout.dart';

import '../support/schema_v22.dart';
import '../support/schema_v23.dart';

const _rows = [
  'INSERT INTO workouts (id, started_at, completed_at) VALUES '
      "('w', '2026-12-01T09:00:00.000Z', '2026-12-01T09:40:00.000Z')",
  'DELETE FROM sync_outbox',
];

/// Schema 24: a workout says which health store it was imported from.
/// Run from 23, and from 22 through the planned week (23).
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  for (final (from, open) in [
    (23, () => databaseOfSchema23(rows: _rows)),
    (22, () => databaseOfSchema22(rows: _rows)),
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
    expect(db.schemaVersion, greaterThanOrEqualTo(24));
  });

  test('24: old workouts were logged here', () async {
    final workout = await WorkoutRepository(db).find('w');
    expect(workout!.importedFrom, isNull);
    expect(workout.isImported, isFalse);
  });

  test('24: the mark is stored and sent with the workout', () async {
    await WorkoutRepository(db).setImportedFrom('w', importedFromAppleHealth);
    final workout = await WorkoutRepository(db).find('w');
    expect(workout!.importedFrom, importedFromAppleHealth);
    final sent = await db
        .customSelect("SELECT row_id FROM sync_outbox WHERE row_id = 'w'")
        .get();
    expect(sent, hasLength(1));
  });
}
