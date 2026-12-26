import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../support/schema_v27.dart';

const _rows = [
  'INSERT INTO workouts (id, started_at, program_id, cycle, week_number, '
      "day_id) VALUES ('w', '2026-12-01T09:00:00.000Z', 'p', 1, 1, 'd1')",
  'DELETE FROM sync_outbox',
];

/// Schema 28: the wellness days, kept on the phone only.
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  late AppDatabase db;

  setUp(() => db = databaseOfSchema27(rows: _rows));
  tearDown(() => db.close());

  test('comes to the current schema with the data kept', () async {
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), db.schemaVersion);
    expect(db.schemaVersion, greaterThanOrEqualTo(28));
    expect(await WorkoutRepository(db).find('w'), isNotNull);
  });

  test('starts without wellness days and keeps them, logged to sync '
      'from schema 30 on', () async {
    final days = WellnessRepository(db);
    expect(await days.all(), isEmpty);
    final day = WellnessDay(day: CalendarDay(2026, 12, 13), steps: 4000);
    expect(await days.put(day, DateTime.utc(2026, 12, 13)), isTrue);
    expect((await days.all()).single.steps, 4000);
    final logged = await db
        .customSelect('SELECT collection, row_id FROM sync_outbox')
        .get();
    expect(
      logged.map(
        (r) => '${r.read<String>('collection')}/${r.read<String>('row_id')}',
      ),
      ['wellness_days/2026-12-13'],
    );
  });
}
