import 'dart:io';

import 'package:drift/native.dart';
import 'package:soretoday/data/db/app_database.dart';

/// The tables, indexes and sync triggers of schema 13 exactly as the app
/// of that schema created them (dumped from `sqlite_master` of an app at
/// schema 13), one statement per block between `;;` lines.
List<String> _schemaV13() =>
    File('test/fixtures/schema_v13.sql')
        .readAsStringSync()
        .split('\n;;\n')
        .map((statement) => statement.trim())
        .where((statement) => statement.isNotEmpty)
        .toList();

/// An in-memory database at schema 13 holding [rows], for testing the
/// upgrade through every later step.
AppDatabase databaseOfSchema13({List<String> rows = const []}) => AppDatabase(
  NativeDatabase.memory(
    setup: (raw) {
      for (final statement in [..._schemaV13(), ...rows]) {
        raw.execute(statement);
      }
      raw.execute('PRAGMA user_version = 13');
    },
  ),
);
