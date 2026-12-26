import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';

import '../support/schema_v29.dart';

// Made-up values only.
const _stored = [
  'INSERT INTO wellness_days (id, document, updated_at) VALUES '
      "('2026-12-12', '{\"steps\":4000}', '2026-12-12T09:00:00.000Z')",
  'INSERT INTO wellness_check_ins (id, document, updated_at) VALUES '
      "('2026-12-12', '{\"soreness\":2,\"rested\":4,\"stress\":1,"
      "\"answeredAt\":\"2026-12-12T07:00:00.000Z\"}', "
      "'2026-12-12T07:00:00.000Z')",
];
const _account = "INSERT INTO sync_accounts (user_id) VALUES ('lifter')";

Future<List<(String, String)>> _logged(AppDatabase db) async => [
  for (final row
      in await db
          .customSelect(
            'SELECT collection, row_id FROM sync_outbox ORDER BY collection',
          )
          .get())
    (row.read<String>('collection'), row.read<String>('row_id')),
];

/// Schema 30: wellness days and check-ins sync (docs/WELLNESS.md 1.7).
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test('on a phone without an account the stored days are kept and not '
      'logged; later changes are', () async {
    final db = databaseOfSchema29(rows: _stored);
    addTearDown(db.close);
    expect((await WellnessRepository(db).all()).single.steps, 4000);
    expect(await _logged(db), isEmpty);

    await db.customStatement(
      "UPDATE wellness_days SET document = '{\"steps\":4100}'",
    );
    expect(await _logged(db), [('wellness_days', '2026-12-12')]);
  });

  test('on a phone already signed in the stored days and check-ins go up '
      'with the next sync', () async {
    final db = databaseOfSchema29(rows: [..._stored, _account]);
    addTearDown(db.close);
    expect(await _logged(db), [
      ('wellness_check_ins', '2026-12-12'),
      ('wellness_days', '2026-12-12'),
    ]);
  });

  test('a wiped table logs a deletion per row', () async {
    final db = databaseOfSchema29(rows: _stored);
    addTearDown(db.close);
    await WellnessRepository(db).deleteAll();
    expect(await _logged(db), [('wellness_days', '2026-12-12')]);
  });
}
