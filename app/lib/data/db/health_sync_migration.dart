import 'package:drift/drift.dart';

import 'app_database.dart';

/// Schema 36: health data goes to the account only when the lifter says
/// so. An account that has been sending it keeps doing so: it synced with
/// an app that sends wellness data ([from] 30 or later) and there is some
/// here. Anyone else has not said yet, which counts as no.
Future<void> askForHealthSync(
  AppDatabase db,
  Migrator migrator, {
  required int from,
}) async {
  // A table made by the step to 13 already has the column, and its account
  // has yet to sign in.
  if (from < 13) return;
  await migrator.addColumn(db.syncAccounts, db.syncAccounts.sendsHealth);
  if (from < 30) return;
  await db.customStatement(
    'UPDATE sync_accounts SET sends_health = 1 '
    'WHERE last_synced_at IS NOT NULL '
    'AND (EXISTS (SELECT 1 FROM wellness_days) '
    'OR EXISTS (SELECT 1 FROM wellness_check_ins))',
  );
}
