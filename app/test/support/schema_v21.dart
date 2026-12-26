import 'dart:io';

import 'package:drift/native.dart';
import 'package:soretoday/data/db/app_database.dart';

/// The tables, indexes and sync triggers of schema 21 exactly as the app
/// of that schema created them (dumped from `sqlite_master`), one
/// statement per block between `;;` lines.
List<String> _schemaV21() =>
    File('test/fixtures/schema_v21.sql')
        .readAsStringSync()
        .split('\n;;\n')
        .map((statement) => statement.trim())
        .where((statement) => statement.isNotEmpty)
        .toList();

/// An in-memory database at schema 21 holding [rows], for testing the
/// upgrade to 22.
AppDatabase databaseOfSchema21({List<String> rows = const []}) => AppDatabase(
  NativeDatabase.memory(
    setup: (raw) {
      for (final statement in [..._schemaV21(), ...rows]) {
        raw.execute(statement);
      }
      raw.execute('PRAGMA user_version = 21');
    },
  ),
);
