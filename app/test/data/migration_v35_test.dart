import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/domain/run/skipped_day.dart';

import '../support/schema_v34.dart';

/// Schema 35: a program run keeps the days the lifter skipped.
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  late AppDatabase db;

  setUp(
    () => db = databaseOfSchema34(
      rows: [
        "INSERT INTO programs (id, name, document) VALUES ('p', 'P', "
            '\'{"id":"p","name":"P","days":[{"id":"d1","name":"Day 1"}]}\')',
        'INSERT INTO program_runs (program_id, cycle, is_active, started_at, '
            "next_week_number, next_day_id, next_set_at) VALUES ('p', 2, 1, "
            "'2026-12-01T08:00:00.000Z', 1, 'd1', '2026-12-02T08:00:00.000Z')",
      ],
    ),
  );
  tearDown(() => db.close());

  test(
    'an old run comes over with nothing skipped, its pointer kept',
    () async {
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.read<int>('user_version'), db.schemaVersion);
      final run = await ProgramRepository(db).activeRun();
      expect(run!.skipped, isEmpty);
      expect(run.cycle, 2);
      expect(run.pointer?.dayId, 'd1');
    },
  );

  test('skipped days are stored, read back and sent', () async {
    await db.customStatement('DELETE FROM sync_outbox');
    final programs = ProgramRepository(db);
    final day = SkippedDay(
      cycle: 2,
      weekNumber: 1,
      dayId: 'd1',
      skippedAt: DateTime.utc(2026, 12, 21, 8),
    );
    await programs.setSkipped('p', [day]);
    final run = await programs.activeRun();
    expect(run!.skipped.single.toJson(), day.toJson());
    final sent = await db
        .customSelect('SELECT DISTINCT collection, row_id FROM sync_outbox')
        .get();
    expect(
      sent.map((r) => (r.read<String>('collection'), r.read<String>('row_id'))),
      [('program_runs', 'p')],
    );
  });
}
