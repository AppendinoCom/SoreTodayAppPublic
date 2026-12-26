import 'package:drift/drift.dart';

import 'table_specs.dart';

/// The moment of a change as the server writes moments: UTC with six
/// fraction digits. SQLite knows milliseconds.
const _now = "strftime('%Y-%m-%dT%H:%M:%f', 'now') || '000Z'";

/// Triggers that log every insert, update and delete of a synced table in
/// the outbox (`sync_outbox`), unless a sync is writing the server's rows
/// (`sync_pauses` has a row). Kept in the database, so no write of any
/// feature can slip past them.
final List<Trigger> changeTriggers = [
  for (final spec in syncTableSpecs) ...[
    _trigger(spec, 'insert', 'INSERT', [_log(spec, 'NEW')]),
    _trigger(spec, 'update', 'UPDATE', [
      _log(spec, 'NEW'),
      // A changed id is the old row gone.
      _log(
        spec,
        'OLD',
        when: 'OLD.${spec.idColumn} IS NOT NEW.${spec.idColumn}',
      ),
    ]),
    _trigger(spec, 'delete', 'DELETE', [_log(spec, 'OLD')]),
  ],
];

Trigger _trigger(
  SyncTableSpec spec,
  String name,
  String event,
  List<String> body,
) {
  final trigger = 'sync_${spec.table}_$name';
  return Trigger(
    'CREATE TRIGGER $trigger AFTER $event ON ${spec.table} '
    'WHEN NOT EXISTS (SELECT 1 FROM sync_pauses) '
    'BEGIN ${body.join(' ')} END',
    trigger,
  );
}

/// Logs [row] in the outbox, replacing what was logged for it before. Not
/// by `INSERT OR REPLACE`: the conflict clause of the statement that fires
/// a trigger overrides the trigger's own (an `INSERT OR ROLLBACK` into a
/// table would fail on a row logged before), so the old entry goes first.
String _log(SyncTableSpec spec, String row, {String? when}) {
  final id = spec.idIsNumber
      ? 'CAST($row.${spec.idColumn} AS TEXT)'
      : '$row.${spec.idColumn}';
  final parent = spec.parentColumn == null
      ? 'NULL'
      : '$row.${spec.parentColumn}';
  final collection = "'${spec.collection.wireName}'";
  final also = when == null ? '' : ' AND $when';
  return 'DELETE FROM sync_outbox '
      'WHERE collection = $collection AND row_id = $id$also; '
      'INSERT INTO sync_outbox '
      '(collection, row_id, parent_id, changed_at) '
      'SELECT $collection, $id, $parent, $_now'
      '${when == null ? '' : ' WHERE $when'};';
}
