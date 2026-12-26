import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/sync/sync_collection.dart';
import '../../domain/sync/sync_rows.dart';
import '../db/app_database.dart';
import 'table_specs.dart';

/// Reads and writes the rows of synced tables in their wire shape, by the
/// specs of `table_specs.dart`.
class RowAccess {
  RowAccess(this._db);

  final AppDatabase _db;

  /// The wire data of the rows of [collection] with [ids] that exist here.
  Future<Map<String, Map<String, Object?>>> read(
    SyncCollection collection,
    Iterable<String> ids,
  ) async {
    final spec = specOf(collection);
    final found = <String, Map<String, Object?>>{};
    final all = ids.toSet().toList();
    for (var start = 0; start < all.length; start += 400) {
      final part = all.sublist(start, (start + 400).clamp(0, all.length));
      final rows = await _db
          .customSelect(
            'SELECT ${spec.idText} AS sync_id, * FROM ${spec.table} '
            'WHERE ${spec.idText} IN (${List.filled(part.length, '?').join(', ')})',
            variables: [for (final id in part) Variable<String>(id)],
          )
          .get();
      for (final row in rows) {
        found[row.read<String>('sync_id')] = {
          for (final field in spec.fields) field.wire: _readField(row, field),
        };
      }
    }
    return found;
  }

  /// Whether the row of [collection] with [id] exists here.
  Future<bool> exists(SyncCollection collection, String id) async {
    final spec = specOf(collection);
    final row = await _db
        .customSelect(
          'SELECT 1 FROM ${spec.table} WHERE ${spec.idText} = ? LIMIT 1',
          variables: [Variable<String>(id)],
        )
        .getSingleOrNull();
    return row != null;
  }

  /// The ids of the rows of [collection] whose parent is [parentId].
  Future<List<String>> idsUnder(
    SyncCollection collection,
    String parentId,
  ) async {
    final spec = specOf(collection);
    final rows = await _db
        .customSelect(
          'SELECT ${spec.idText} AS sync_id FROM ${spec.table} '
          'WHERE "${spec.parentColumn}" = ?',
          variables: [Variable<String>(parentId)],
        )
        .get();
    return [for (final row in rows) row.read<String>('sync_id')];
  }

  /// Writes [row] as it is, over the row with its id if there is one.
  /// Fields the row does not carry keep their value here.
  Future<void> write(SyncRow row) async {
    final spec = specOf(row.collection);
    final data = row.data!;
    final columns = <String>[spec.idColumn];
    final values = <Variable<Object>>[_idVariable(spec, row.id)];
    for (final field in spec.fields) {
      if (field.sentOnly || !data.containsKey(field.wire)) continue;
      columns.add(field.column);
      values.add(_variable(field.kind, data[field.wire]));
    }
    for (final MapEntry(key: column, value: derive) in spec.derived.entries) {
      columns.add(column);
      values.add(_variable(FieldKind.flag, derive(data)));
    }
    if (spec.writtenAtColumn case final column?) {
      columns.add(column);
      values.add(_variable(FieldKind.instant, row.updatedAt));
    }
    final quoted = [for (final column in columns) '"$column"'];
    final updates = [
      for (final column in quoted.skip(1)) '$column = excluded.$column',
    ];
    await _db.customInsert(
      'INSERT INTO ${spec.table} (${quoted.join(', ')}) '
      'VALUES (${List.filled(columns.length, '?').join(', ')}) '
      'ON CONFLICT ("${spec.idColumn}") DO '
      '${updates.isEmpty ? 'NOTHING' : 'UPDATE SET ${updates.join(', ')}'}',
      variables: values,
      updates: {_table(spec)},
    );
  }

  /// Deletes the row of [collection] with [id]; what hangs under it goes
  /// with it.
  Future<void> delete(SyncCollection collection, String id) async {
    for (final child in SyncCollection.values) {
      if (child.parent != collection || child.parentField == null) continue;
      final spec = specOf(child);
      await _db.customUpdate(
        'DELETE FROM ${spec.table} WHERE "${spec.parentColumn}" = ?',
        variables: [Variable<String>(id)],
        updates: {_table(spec)},
        updateKind: UpdateKind.delete,
      );
    }
    final spec = specOf(collection);
    await _db.customUpdate(
      'DELETE FROM ${spec.table} WHERE ${spec.idText} = ?',
      variables: [Variable<String>(id)],
      updates: {_table(spec)},
      updateKind: UpdateKind.delete,
    );
  }

  TableInfo<Table, Object?> _table(SyncTableSpec spec) =>
      _db.allTables.firstWhere((table) => table.actualTableName == spec.table);
}

Object? _readField(QueryRow row, SyncField field) => switch (field.kind) {
  FieldKind.text => row.readNullable<String>(field.column),
  FieldKind.integer => row.readNullable<int>(field.column),
  FieldKind.real => row.readNullable<double>(field.column),
  FieldKind.flag => row.readNullable<bool>(field.column),
  FieldKind.instant => switch (row.readNullable<DateTime>(field.column)) {
    null => null,
    final moment => instantOf(moment),
  },
  FieldKind.json => switch (row.readNullable<String>(field.column)) {
    null => null,
    final text => jsonDecode(text),
  },
};

Variable<Object> _idVariable(SyncTableSpec spec, String id) =>
    spec.idIsNumber ? Variable<int>(int.parse(id)) : Variable<String>(id);

Variable<Object> _variable(FieldKind kind, Object? value) => switch (kind) {
  FieldKind.text => Variable<String>(value as String?),
  FieldKind.integer => Variable<int>((value as num?)?.toInt()),
  FieldKind.real => Variable<double>((value as num?)?.toDouble()),
  FieldKind.flag => Variable<bool>(value as bool?),
  FieldKind.instant => Variable<DateTime>(
    value == null ? null : DateTime.parse(value as String).toUtc(),
  ),
  FieldKind.json => Variable<String>(value == null ? null : jsonEncode(value)),
};
