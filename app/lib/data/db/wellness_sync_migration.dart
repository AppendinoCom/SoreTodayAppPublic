import 'package:drift/drift.dart';

import '../../domain/sync/sync_rows.dart';
import '../sync/change_triggers.dart';
import 'app_database.dart';

/// Trigger name prefixes of the wellness tables, whose triggers come with
/// schema 30 rather than with their tables (28, 29).
const wellnessTriggerPrefixes = [
  'sync_wellness_days_',
  'sync_wellness_check_ins_',
];

/// Schema 30 (docs/WELLNESS.md 1.7): the wellness days and check-ins sync
/// like the rest of the lifter's data. Their change triggers come now;
/// on a device whose data already belongs to an account, the days and
/// check-ins stored before go up with the next sync, as if just written.
/// Without an account nothing is logged: the first sign-in sends
/// everything anyway.
Future<void> syncWellness(AppDatabase db, Migrator migrator) async {
  for (final trigger in changeTriggers) {
    if (wellnessTriggerPrefixes.any(trigger.entityName.startsWith)) {
      await migrator.create(trigger);
    }
  }
  final account = await db
      .customSelect('SELECT 1 FROM sync_accounts LIMIT 1')
      .getSingleOrNull();
  if (account == null) return;
  final now = instantOf(DateTime.now());
  for (final (table, collection) in const [
    ('wellness_days', 'wellness_days'),
    ('wellness_check_ins', 'wellness_check_ins'),
  ]) {
    await db.customInsert(
      'INSERT OR REPLACE INTO sync_outbox '
      '(collection, row_id, parent_id, changed_at) '
      "SELECT '$collection', id, NULL, ? FROM $table",
      variables: [Variable<String>(now)],
    );
  }
}
