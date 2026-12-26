import 'dart:io';

import 'package:drift/native.dart';
import 'package:soretoday/data/db/app_database.dart';

/// The tables, indexes and sync triggers of schema 24 exactly as the app
/// of that schema created them (dumped from `sqlite_master` of a fresh
/// database, with the column schema 25 added taken out), one
/// statement per block between `;;` lines.
List<String> _schemaV24() =>
    File('test/fixtures/schema_v24.sql')
        .readAsStringSync()
        .split('\n;;\n')
        .map((statement) => statement.trim())
        .where((statement) => statement.isNotEmpty)
        .toList();

/// An in-memory database at schema 24 holding [rows], for testing the
/// upgrade to 25.
AppDatabase databaseOfSchema24({List<String> rows = const []}) => AppDatabase(
  NativeDatabase.memory(
    setup: (raw) {
      for (final statement in [..._schemaV24(), ...rows]) {
        raw.execute(statement);
      }
      raw.execute('PRAGMA user_version = 24');
    },
  ),
);
