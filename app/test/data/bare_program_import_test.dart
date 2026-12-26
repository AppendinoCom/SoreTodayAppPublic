import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/legacy_import_service.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/plan/program_source.dart';

import '../support/legacy_export_fixture.dart';
import '../support/test_database.dart';

void main() {
  test('an export passes through untouched', () {
    final source = jsonEncode(legacyExportFixture);
    expect(asLegacyExport(source), source);
  });

  test('a bare program imports as a run with no history', () async {
    final db = testDatabase();
    addTearDown(db.close);
    final programs = ProgramRepository(db);
    final source = File('test/fixtures/legacy/Custom-Program-Template.json')
        .readAsStringSync();

    final summary = await LegacyImportService(
      db,
      ExerciseRepository(db),
      programs,
      WorkoutRepository(db),
    ).importExport(asLegacyExport(source), at: DateTime.utc(2026, 12, 5));

    expect(summary.workoutCount, 0);
    final run = await programs.activeRun();
    expect(run!.cycle, 1);
    expect(run.program.days, isNotEmpty);
  });
}
