import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/legacy_import_service.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/workout_repository.dart';

import '../support/legacy_export_fixture.dart';
import '../support/test_database.dart';

void main() {
  late AppDatabase db;
  late ExerciseRepository exercises;
  late ProgramRepository programs;
  late WorkoutRepository workouts;
  late LegacyImportService service;
  final source = jsonEncode(legacyExportFixture);
  final now = DateTime.utc(2026, 12, 5);

  setUp(() {
    db = testDatabase();
    exercises = ExerciseRepository(db);
    programs = ProgramRepository(db);
    workouts = WorkoutRepository(db);
    service = LegacyImportService(db, exercises, programs, workouts);
  });
  tearDown(() => db.close());

  test('brings in the program, its run and the training log', () async {
    final summary = await service.importExport(source, at: now);
    expect(summary.programName, 'P');
    expect(summary.workoutCount, 4);
    expect(summary.setCount, 7);
    expect(summary.noteCount, 1);

    final run = (await programs.activeRun())!;
    expect(run.cycle, 2);
    expect(run.program.days, hasLength(2));
    expect(run.program.exercises, isEmpty);
    expect(run.changes, hasLength(3));
    expect(
      [for (final slot in run.day(2, 'd1').slots) slot.exerciseId],
      ['dip', 'hammer'],
    );

    final catalogue = await exercises.all();
    expect(catalogue.keys, containsAll(['press', 'curl', 'dip', 'hammer']));
    expect(catalogue['hammer']!.primaryMuscles, ['Biceps']);
    expect(
      (await exercises.latestNotes({'press'}))['press']!.text,
      'L3, ski handle',
    );
    expect(await workouts.ofRun('p', 2), hasLength(2));
  });

  test('importing the same file again changes nothing', () async {
    await service.importExport(source, at: now);
    await service.importExport(source, at: now);
    expect(await db.select(db.workouts).get(), hasLength(4));
    expect(await db.select(db.loggedSets).get(), hasLength(7));
    expect(await db.select(db.slotChanges).get(), hasLength(3));
    expect(await db.select(db.exerciseNotes).get(), hasLength(1));
    expect(await db.select(db.programRuns).get(), hasLength(1));
  });

  test('refuses a file that is not an export', () async {
    for (final junk in ['not json', '[1, 2]', '{"program": {"weeks": 3}}']) {
      await expectLater(
        service.importExport(junk, at: now),
        throwsA(isA<NotALegacyExport>()),
      );
    }
    expect(await programs.activeRun(), isNull);
  });
}
