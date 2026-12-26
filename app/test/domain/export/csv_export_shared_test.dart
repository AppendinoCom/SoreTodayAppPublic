import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/export/backup_codec.dart';
import 'package:soretoday/domain/export/csv_export.dart';
import 'package:soretoday/domain/export/csv_format.dart';
import 'package:soretoday/domain/settings/distance_unit.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';

/// The cases the API is held to as well, so a file exported on the web and
/// in the app is the same (`api/src/testing/csv-export.shared.test.ts`).
void main() {
  final shared = jsonDecode(
    File('../fixtures/csv-export.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final backup = backupFromJson(shared['backup']);
  final notes = [...backup.notes]
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  for (final each in (shared['cases']! as List).cast<Map<String, Object?>>()) {
    test(each['name']! as String, () {
      final files = buildCsvExport(
        CsvExportInput(
          workouts: backup.workouts,
          exerciseNames: {
            for (final exercise in backup.exercises) exercise.id: exercise.name,
          },
          programs: {
            for (final entry in backup.programs)
              entry.program.id: entry.program,
          },
          notes: notes,
          weighIns: backup.weighIns,
          measurements: backup.measurements,
          weightUnit: WeightUnit.values.byName(each['weightUnit']! as String),
          distanceUnit: DistanceUnit.values.byName(
            each['distanceUnit']! as String,
          ),
        ),
      );
      expect(
        {for (final file in files) file.name: _records(file.text)},
        {
          for (final MapEntry(:key, :value)
              in (each['files']! as Map<String, Object?>).entries)
            key: value,
        },
      );
    });
  }
}

List<String> _records(String text) {
  expect(text, startsWith(csvByteOrderMark));
  final records = text.substring(csvByteOrderMark.length).split(csvLineEnd);
  expect(records.removeLast(), isEmpty);
  return records;
}
