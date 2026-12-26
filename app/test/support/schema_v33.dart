import 'dart:io';

import 'package:drift/native.dart';
import 'package:soretoday/data/db/app_database.dart';

/// The tables, indexes and sync triggers of schema 33 exactly as the app
/// of that schema created them (dumped from `sqlite_master` of a fresh
/// database), one statement per block between `;;` lines.
List<String> _schemaV33() =>
    File('test/fixtures/schema_v33.sql')
        .readAsStringSync()
        .split('\n;;\n')
        .map((statement) => statement.trim())
        .where((statement) => statement.isNotEmpty)
        .toList();

/// An in-memory database at schema 33 holding [rows], for testing the
/// upgrade to 34.
AppDatabase databaseOfSchema33({List<String> rows = const []}) => AppDatabase(
  NativeDatabase.memory(
    setup: (raw) {
      for (final statement in [..._schemaV33(), ...rows]) {
        raw.execute(statement);
      }
      raw.execute('PRAGMA user_version = 33');
    },
  ),
);
