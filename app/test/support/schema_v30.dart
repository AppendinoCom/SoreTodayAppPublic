import 'dart:io';

import 'package:drift/native.dart';
import 'package:soretoday/data/db/app_database.dart';

/// The tables, indexes and sync triggers of schema 30 exactly as the app
/// of that schema created them (dumped from `sqlite_master` of a fresh
/// database), one statement per block between `;;` lines.
List<String> _schemaV30() =>
    File('test/fixtures/schema_v30.sql')
        .readAsStringSync()
        .split('\n;;\n')
        .map((statement) => statement.trim())
        .where((statement) => statement.isNotEmpty)
        .toList();

/// An in-memory database at schema 30 holding [rows], for testing the
/// upgrade to 31.
AppDatabase databaseOfSchema30({List<String> rows = const []}) => AppDatabase(
  NativeDatabase.memory(
    setup: (raw) {
      for (final statement in [..._schemaV30(), ...rows]) {
        raw.execute(statement);
      }
      raw.execute('PRAGMA user_version = 30');
    },
  ),
);
