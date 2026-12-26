import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../support/schema_v28.dart';

const _rows = [
  'INSERT INTO wellness_days (id, document, updated_at) VALUES '
      "('2026-12-13', '{\"steps\":4000}', '2026-12-13T09:00:00.000Z')",
  'DELETE FROM sync_outbox',
];

/// Schema 29: the morning check-ins (synced from schema 30).
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  late AppDatabase db;

  setUp(() => db = databaseOfSchema28(rows: _rows));
  tearDown(() => db.close());

  test('comes to the current schema with the wellness days kept', () async {
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), db.schemaVersion);
    expect(db.schemaVersion, greaterThanOrEqualTo(29));
    expect((await WellnessRepository(db).all()).single.steps, 4000);
  });

  test('starts without check-ins and keeps them, logged to sync from '
      'schema 30 on', () async {
    final checkIns = CheckInRepository(db);
    expect(await checkIns.all(), isEmpty);
    await checkIns.save(
      CheckIn(
        day: CalendarDay(2026, 12, 13),
        soreness: 2,
        rested: 4,
        stress: 2,
        answeredAt: DateTime.utc(2026, 12, 13, 7),
      ),
    );
    expect((await checkIns.all()).single.rested, 4);
    final logged = await db
        .customSelect('SELECT collection, row_id FROM sync_outbox')
        .get();
    expect(
      logged.map(
        (r) => (r.read<String>('collection'), r.read<String>('row_id')),
      ),
      [('wellness_check_ins', '2026-12-13')],
    );
  });
}
