import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/sync/account_store.dart';

import '../support/schema_v34.dart';

const _syncedAccount =
    'INSERT INTO sync_accounts (user_id, cursor, last_synced_at) '
    "VALUES ('lifter', 7, '2026-12-20T08:00:00.000Z')";
const _newAccount =
    "INSERT INTO sync_accounts (user_id, cursor) VALUES ('lifter', 0)";
const _night =
    'INSERT INTO wellness_days (id, document, updated_at) '
    "VALUES ('2026-12-20', '{}', '2026-12-20T08:00:00.000Z')";
const _checkIn =
    'INSERT INTO wellness_check_ins (id, document, updated_at) '
    "VALUES ('2026-12-20', '{}', '2026-12-20T08:00:00.000Z')";

/// Schema 36: an account that already sends health data keeps doing so;
/// every other one is asked.
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  Future<bool?> answerAfter(List<String> rows) async {
    final AppDatabase db = databaseOfSchema34(rows: rows);
    addTearDown(db.close);
    return AccountStore(db).sendsHealth();
  }

  test('an account that syncs nights or check-ins keeps it on', () async {
    expect(await answerAfter([_syncedAccount, _night]), isTrue);
    expect(await answerAfter([_syncedAccount, _checkIn]), isTrue);
  });

  test('an account that never sent any has yet to say', () async {
    expect(await answerAfter([_syncedAccount]), isNull);
    expect(await answerAfter([_newAccount, _night]), isNull);
  });

  test('a phone without an account comes over as it was', () async {
    expect(await answerAfter([_night]), isNull);
  });
}
