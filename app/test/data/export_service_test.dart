import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/data_reset_service.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_library_service.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/export_service.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/legacy_import_service.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/export/backup_codec.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/exercise_matching.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/progression/progression_rule.dart';
import 'package:soretoday/domain/run/program_run.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../support/legacy_export_fixture.dart';
import '../support/test_database.dart';

final _now = DateTime.utc(2026, 12, 5, 9);

ExportService _exportOf(AppDatabase db) => ExportService(
  db,
  ExerciseRepository(db),
  ProgramRepository(db),
  WorkoutRepository(db),
  SettingsRepository(db),
  RoutineRepository(db),
  GymRepository(db),
);

/// A database with the legacy fixture imported and two settings changed.
Future<AppDatabase> _filledDatabase() async {
  final db = testDatabase();
  await LegacyImportService(
    db,
    ExerciseRepository(db),
    ProgramRepository(db),
    WorkoutRepository(db),
  ).importExport(jsonEncode(legacyExportFixture), at: DateTime.utc(2026, 3));
  final settings = SettingsRepository(db);
  await settings.put('weightUnit', 'lb');
  await settings.put('plates', {
    'bar': 15,
    'plates': [20, 5],
  });
  return db;
}

void main() {
  // A restore is tried between two databases, each in its own memory.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;

  setUp(() async => db = await _filledDatabase());
  tearDown(() => db.close());

  test('a snapshot holds everything the database does', () async {
    final backup = await _exportOf(db).snapshot(at: _now);
    expect(backup.exportedAt, _now);
    expect(backup.settings['weightUnit'], 'lb');
    expect([
      for (final exercise in backup.exercises) exercise.id,
    ], containsAll(['press', 'curl', 'dip', 'hammer', 'row']));

    final program = backup.programs.single;
    expect(program.program.id, 'p');
    expect(program.program.exercises, isEmpty);
    expect(program.run!.cycle, 2);
    expect(program.run!.isActive, isTrue);
    expect(program.changes, hasLength(3));

    expect(backup.summary.workoutCount, 4);
    expect(backup.summary.setCount, 7);
    expect(backup.notes.single.text, 'L3, ski handle');
    expect(backup.progressResets.keys, ['dip']);

    // Oldest workout first, and sets in the order of the sheet.
    final starts = [for (final workout in backup.workouts) workout.startedAt];
    expect(starts, [...starts]..sort());
    final press = backup.workouts
        .expand((workout) => workout.exercises)
        .firstWhere((exercise) => exercise.exerciseId == 'press');
    expect(
      [for (final set in press.sets) set.type.name],
      ['warmup', 'working'],
    );
  });

  test('a backup restored into an empty app gives the same backup', () async {
    final service = _exportOf(db);
    final text = encodeBackup(await service.snapshot(at: _now));

    final other = testDatabase();
    addTearDown(other.close);
    await _exportOf(other).restore(decodeBackup(text));
    expect(encodeBackup(await _exportOf(other).snapshot(at: _now)), text);

    final run = (await ProgramRepository(other).activeRun())!;
    expect(run.cycle, 2);
    expect(
      [for (final slot in run.day(2, 'd1').slots) slot.exerciseId],
      ['dip', 'hammer'],
    );
    expect((await SettingsRepository(other).all())['weightUnit'], 'lb');
  });

  test(
    'a restore brings back "up next" and the lifter’s own exercises',
    () async {
      final pointer = RunPointer(
        weekNumber: 1,
        dayId: 'd1',
        setAt: DateTime.utc(2026, 12, 4),
      );
      await ProgramRepository(db).setPointer('p', pointer);
      final exercises = ExerciseRepository(db);
      await exercises.saveCustom(
        const Exercise(id: 'own.1', name: 'Mine', inputMode: SetInputMode.time),
      );
      await exercises.saveCustom(
        const Exercise(id: 'own.2', name: 'Gone', isArchived: true),
      );
      final text = encodeBackup(await _exportOf(db).snapshot(at: _now));

      final other = testDatabase();
      addTearDown(other.close);
      await _exportOf(other).restore(decodeBackup(text));

      final next = (await ProgramRepository(other).activeRun())!.pointer!;
      expect(
        (next.weekNumber, next.dayId, next.setAt),
        (1, 'd1', DateTime.utc(2026, 12, 4)),
      );
      final restored = await ExerciseRepository(other).all();
      final mine = restored['own.1']!, gone = restored['own.2']!;
      expect((mine.isCustom, mine.inputMode), (true, SetInputMode.time));
      expect((gone.isCustom, gone.isArchived), (true, true));
      expect(restored['dip']!.isCustom, isFalse);
    },
  );

  test('a restore brings back what the workout screen recorded', () async {
    final at = DateTime.utc(2026, 12, 5, 8);
    await WorkoutRepository(db).saveAll([
      Workout(
        id: 'free',
        startedAt: at,
        exercises: [
          WorkoutExercise(
            exerciseId: 'dip',
            extraSets: const {SetType.working: 2},
            sets: [
              LoggedSet(
                type: SetType.working,
                index: 0,
                loggedAt: at,
                seconds: 45,
              ),
            ],
          ),
          const WorkoutExercise(exerciseId: 'hammer', isSkipped: true),
        ],
      ),
    ]);
    final text = encodeBackup(await _exportOf(db).snapshot(at: _now));

    final other = testDatabase();
    addTearDown(other.close);
    await _exportOf(other).restore(decodeBackup(text));

    final restored = (await WorkoutRepository(other).find('free'))!;
    final [hang, passed] = restored.exercises;
    expect(hang.extraSets, {SetType.working: 2});
    expect(hang.sets.single.seconds, 45);
    expect(passed.isSkipped, isTrue);
  });

  group('with the exercise library', () {
    const libraryText =
        '{"version":"v1","exercises":['
        '{"id":"0025","name":"Barbell Bench Press","muscles":["Chest"],'
        '"equipment":["barbell"],"steps":["Lie down.","Press."]},'
        '{"id":"0294","name":"Dumbbell Biceps Curl","muscles":["Biceps"],'
        '"equipment":["dumbbell"],"steps":["Curl."]}]}';

    Future<LibraryMatcher> library() async =>
        LibraryMatcher(decodeExerciseLibrary(libraryText));

    Future<void> bringLibrary(AppDatabase db) => ExerciseLibraryService(
      db,
      ExerciseRepository(db),
      SettingsRepository(db),
      library,
    ).sync();

    test('a backup leaves the untouched library out', () async {
      await bringLibrary(db);
      await ExerciseRepository(db)
          .setVideoUrl('lib.0294', 'https://youtu.be/abcdefghijk');

      final backup = await _exportOf(db).snapshot(at: _now);
      final ids = [for (final exercise in backup.exercises) exercise.id];
      expect(ids, contains('lib.0294'));
      expect(ids, isNot(contains('lib.0025')));
      expect(backup.settings.keys, isNot(contains(libraryVersionKey)));
      expect(encodeBackup(backup), isNot(contains('Lie down.')));
    });

    test('a restore keeps what an exercise took from the library', () async {
      final exercises = ExerciseRepository(db);
      await exercises.saveAll(const [
        Exercise(id: 'db-bicep-curl', name: 'DB Bicep Curl'),
      ]);
      await exercises.saveCustom(
        const Exercise(
          id: 'own.1',
          name: 'Mine',
          primaryMuscles: ['Chest'],
          equipment: ['cable', 'bench'],
          instructions: ['Pull.'],
        ),
      );
      await bringLibrary(db);
      await exercises.setVideoUrl('lib.0025', 'https://youtu.be/abcdefghijk');
      final text = encodeBackup(await _exportOf(db).snapshot(at: _now));

      final other = testDatabase();
      addTearDown(other.close);
      await bringLibrary(other);
      await SettingsRepository(other).put(libraryVersionKey, 'v9');
      await _exportOf(other).restore(decodeBackup(text));

      final restored = await ExerciseRepository(other).all();
      final curl = restored['db-bicep-curl']!;
      expect((curl.source, curl.libraryId), (ExerciseSource.program, '0294'));
      expect(curl.equipment, ['dumbbell']);
      expect(curl.instructions, ['Curl.']);
      final mine = restored['own.1']!;
      expect(mine.source, ExerciseSource.own);
      expect(mine.equipment, ['cable', 'bench']);
      expect(mine.instructions, ['Pull.']);
      final bench = restored['lib.0025']!;
      expect(bench.source, ExerciseSource.library);
      expect(bench.videoUrl, 'https://youtu.be/abcdefghijk');
      expect(bench.instructions, ['Lie down.', 'Press.']);
      expect(restored['lib.0294']!.source, ExerciseSource.library);
      expect((await SettingsRepository(other).all())[libraryVersionKey], 'v9');
      final again = await _exportOf(other).snapshot(at: _now);
      expect(
        {
          for (final exercise in again.exercises)
            exercise.id: exercise.toJson(),
        },
        {
          for (final exercise in decodeBackup(text).exercises)
            exercise.id: exercise.toJson(),
        },
      );
    });
  });

  test(
    'a restore brings back routines and workouts outside a program',
    () async {
      const upper = Routine(
        id: 'r.upper',
        name: 'Upper',
        slots: [
          Slot(
            id: 'u1',
            exerciseId: 'press',
            sets: [PlannedSet(), PlannedSet()],
          ),
        ],
      );
      final routines = RoutineRepository(db);
      await routines.save(
        const Routine(id: 'r.legs', name: 'Legs'),
        at: DateTime.utc(2026, 11),
      );
      await routines.save(upper, at: DateTime.utc(2026, 11, 2));
      await routines.reorder(['r.upper', 'r.legs']);
      final workouts = WorkoutRepository(db);
      final fromRoutine = await workouts.start(
        plan: upper,
        routineId: 'r.upper',
        name: 'Upper',
        at: DateTime.utc(2026, 12, 2, 18),
      );
      final empty = await workouts.start(at: DateTime.utc(2026, 12, 3, 18));
      final text = encodeBackup(await _exportOf(db).snapshot(at: _now));

      final other = testDatabase();
      addTearDown(other.close);
      final backup = decodeBackup(text);
      expect(backup.summary.routineCount, 2);
      await _exportOf(other).restore(backup);
      expect(encodeBackup(await _exportOf(other).snapshot(at: _now)), text);

      final restored = await RoutineRepository(other).all();
      expect(
        [for (final entry in restored) entry.routine.name],
        ['Upper', 'Legs'],
      );
      expect(restored.first.createdAt.toUtc(), DateTime.utc(2026, 11, 2));
      expect(restored.first.routine.slots.single.sets, hasLength(2));
      // The routine knows its workout again.
      expect(
        restored.first.lastTrainedAt!.toUtc(),
        DateTime.utc(2026, 12, 2, 18),
      );

      final workout = (await WorkoutRepository(other).find(fromRoutine.id))!;
      expect(workout.isFree, isTrue);
      expect(workout.routineId, 'r.upper');
      expect(workout.name, 'Upper');
      expect(workout.plan!.slots.single.id, 'u1');
      final bare = (await WorkoutRepository(other).find(empty.id))!;
      expect((bare.plan, bare.routineId, bare.name), (null, null, null));
    },
  );

  test('progression rules of routines, days and exercises survive a '
      'backup', () async {
    const legs = Routine(
      id: 'r.legs',
      name: 'Legs',
      progression: ProgressionRule.greyskull,
      slots: [
        Slot(
          id: 'l1',
          exerciseId: 'squat',
          sets: [PlannedSet()],
          progression: ProgressionRule.none,
        ),
        Slot(id: 'l2', exerciseId: 'plank', inputMode: SetInputMode.time),
      ],
    );
    await RoutineRepository(db).save(legs, at: DateTime.utc(2026, 11));
    await ProgramRepository(db).save(
      const Program(
        id: 'own.rules',
        name: 'Rules',
        days: [
          Routine(
            id: 'd1',
            name: 'Push',
            progression: ProgressionRule.doubleProgression,
          ),
        ],
      ),
    );
    final workout = await WorkoutRepository(db)
        .start(plan: legs, at: DateTime.utc(2026, 12, 2, 18));
    final text = encodeBackup(await _exportOf(db).snapshot(at: _now));

    final other = testDatabase();
    addTearDown(other.close);
    await _exportOf(other).restore(decodeBackup(text));

    final routine = (await RoutineRepository(
      other,
    ).all()).singleWhere((entry) => entry.routine.id == 'r.legs').routine;
    expect(routine.progression, ProgressionRule.greyskull);
    expect(routine.slots.first.progression, ProgressionRule.none);
    expect(routine.slots.last.progression, isNull);
    final program = (await ProgramRepository(other).forEditing('own.rules'))!
        .program;
    expect(program.days.single.progression, ProgressionRule.doubleProgression);
    final restored = (await WorkoutRepository(other).find(workout.id))!;
    expect(restored.plan!.progression, ProgressionRule.greyskull);
  });

  test('gyms and the one trained at travel with a backup', () async {
    final gyms = GymRepository(db);
    await gyms.save(
      const Gym(
        id: 'home',
        name: 'Home',
        equipment: {'dumbbell', 'flat-bench'},
        note: 'Garage',
      ),
    );
    await gyms.save(const Gym(id: 'park', name: 'Park'));
    await SettingsRepository(db).put(AppPrefs.keyActiveGym, 'park');
    final text = encodeBackup(await _exportOf(db).snapshot(at: _now));

    final other = testDatabase();
    addTearDown(other.close);
    await _exportOf(other).restore(decodeBackup(text));
    final restored = await GymRepository(other).all();
    expect([for (final gym in restored) gym.id], ['home', 'park']);
    expect(restored.first.equipment, {'dumbbell', 'flat-bench'});
    expect(restored.first.note, 'Garage');
    final settings = await SettingsRepository(other).all();
    expect(AppPrefs.fromMap(settings).activeGymId, 'park');
    expect(encodeBackup(await _exportOf(other).snapshot(at: _now)), text);
  });

  test('a backup from before gyms restores without any', () async {
    final json = jsonDecode(
      encodeBackup(await _exportOf(db).snapshot(at: _now)),
    ) as Map<String, Object?>;
    json.remove('gyms');
    final other = testDatabase();
    addTearDown(other.close);
    await _exportOf(other).restore(decodeBackup(jsonEncode(json)));
    expect(await GymRepository(other).all(), isEmpty);
  });

  test('restoring the same backup again changes nothing', () async {
    final service = _exportOf(db);
    final backup = await service.snapshot(at: _now);
    await service.restore(backup);
    await service.restore(backup);
    expect(await db.select(db.workouts).get(), hasLength(4));
    expect(await db.select(db.loggedSets).get(), hasLength(7));
    expect(await db.select(db.slotChanges).get(), hasLength(3));
    expect(await db.select(db.exerciseNotes).get(), hasLength(1));
    expect(await db.select(db.programRuns).get(), hasLength(1));
    expect(
      encodeBackup(await service.snapshot(at: _now)),
      encodeBackup(backup),
    );
  });

  test('a restore adds to what is there and moves the active run', () async {
    final backup = await _exportOf(db).snapshot(at: _now);

    final other = testDatabase();
    addTearDown(other.close);
    final fixture =
        jsonDecode(jsonEncode(legacyExportFixture)) as Map<String, Object?>;
    final program = fixture['program']! as Map<String, Object?>;
    fixture['programId'] = program['program_id'] = 'other';
    program['program_name'] = 'Other';
    fixture['cycleCount'] = 1;
    await LegacyImportService(
      other,
      ExerciseRepository(other),
      ProgramRepository(other),
      WorkoutRepository(other),
    ).importExport(jsonEncode(fixture), at: DateTime.utc(2026, 2));
    expect((await ProgramRepository(other).activeRun())!.program.id, 'other');

    await _exportOf(other).restore(backup);
    expect(await other.select(other.programs).get(), hasLength(2));
    expect(await other.select(other.workouts).get(), hasLength(8));
    final runs = await other.select(other.programRuns).get();
    expect(
      [
        for (final run in runs)
          if (run.isActive) run.programId,
      ],
      ['p'],
    );
  });

  test('the backup is written as a file named by its day', () async {
    final directory = await Directory.systemTemp.createTemp('backup-test');
    addTearDown(() => directory.delete(recursive: true));
    final file = await _exportOf(db).writeBackupFile(directory, at: _now);
    expect(file.path, endsWith(backupFileName(_now)));
    final read = decodeBackup(await file.readAsString());
    expect(read.summary.workoutCount, 4);
  });

  group('deleting', () {
    test('the history takes the log and leaves the rest', () async {
      await DataResetService(db).deleteHistory();
      expect(await db.select(db.workouts).get(), isEmpty);
      expect(await db.select(db.workoutExercises).get(), isEmpty);
      expect(await db.select(db.loggedSets).get(), isEmpty);
      expect(await db.select(db.progressResets).get(), isEmpty);

      expect(await db.select(db.exerciseNotes).get(), hasLength(1));
      expect(await db.select(db.slotChanges).get(), hasLength(3));
      expect((await ProgramRepository(db).activeRun())!.cycle, 2);
      expect((await SettingsRepository(db).all())['weightUnit'], 'lb');
    });

    test('everything leaves only the settings', () async {
      // A day's Readiness answer is kept there too, but it is no setting.
      final settings = SettingsRepository(db);
      final before = (await settings.all()).keys.toSet();
      await settings.put('readinessPlan.2026-12-23', {'score': 18});
      await settings.put('readinessChoices', ['2026-12-15:lighter']);
      await DataResetService(db).deleteEverything();
      expect((await settings.all()).keys.toSet(), before);
      // The sync bookkeeping stays: the deletions still go to the account.
      for (final table in db.allTables) {
        if (table.actualTableName.startsWith('sync_')) continue;
        final rows = await db.select(table).get();
        expect(rows, table == db.appSettings ? hasLength(2) : isEmpty);
      }
      expect(await ProgramRepository(db).activeRun(), isNull);
    });
  });
}
