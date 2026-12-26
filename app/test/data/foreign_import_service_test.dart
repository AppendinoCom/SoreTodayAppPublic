import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/export_service.dart';
import 'package:soretoday/data/foreign_import_service.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/import/foreign_exercises.dart';
import 'package:soretoday/domain/import/foreign_history.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/exercise_matching.dart';
import 'package:soretoday/domain/model/exercise.dart';

import '../domain/import/foreign_samples.dart';
import '../support/test_database.dart';

final _library = LibraryMatcher(
  ExerciseLibrary(
    version: 't',
    entries: const [
      LibraryEntry(id: '0025', name: 'Barbell Bench Press'),
      LibraryEntry(id: '0685', name: 'Run'),
    ],
  ),
);

void main() {
  late AppDatabase db;
  late ExerciseRepository exercises;
  late ForeignImportService service;

  setUp(() {
    db = testDatabase();
    exercises = ExerciseRepository(db);
    service = ForeignImportService(
      db,
      exercises,
      WorkoutRepository(db),
      () async => _library,
    );
  });
  tearDown(() => db.close());

  Future<AppBackupCounts> counts() async {
    final backup = await ExportService(
      db,
      exercises,
      ProgramRepository(db),
      WorkoutRepository(db),
      SettingsRepository(db),
      RoutineRepository(db),
      GymRepository(db),
    ).snapshot(at: DateTime.utc(2026, 12, 5));
    return (
      workouts: backup.workouts.length,
      sets: backup.summary.setCount,
      exercises: backup.exercises.length,
      notes: backup.notes.length,
    );
  }

  test('the preview writes nothing', () async {
    final import = await service.preview(ForeignFormat.hevy, hevyKg);
    expect(import.workouts, hasLength(2));
    expect((await counts()).workouts, 0);
    expect(await exercises.all(), isEmpty);
  });

  test('saves workouts, new exercises and notes', () async {
    final import = await service.preview(ForeignFormat.hevy, hevyKg);
    final result = await service.save(import);
    expect(result.addedWorkouts, 2);
    expect(result.updatedWorkouts, 0);
    expect(result.setCount, 7);
    expect(result.createdExercises, 2);
    expect(result.noteCount, 1);

    final all = await exercises.all();
    final plank = all[importedExerciseId('Plank')]!;
    expect(plank.source, ExerciseSource.own);
    expect(plank.isCustom, isTrue);
    // A library exercise the database lacked is put in.
    expect(all['lib.0025']!.source, ExerciseSource.library);

    final saved = (await WorkoutRepository(db).find(import.workouts.first.id))!;
    expect(saved.isFree, isTrue);
    expect(saved.name, 'Push Day');
    expect(saved.exercises.first.sets, hasLength(4));
    expect(saved.exercises.first.sets[1].rir, 1.5);
    expect(saved.plan!.slots, hasLength(3));
  });

  test('importing the same file twice adds nothing', () async {
    await service.save(await service.preview(ForeignFormat.hevy, hevyKg));
    final once = await counts();
    final again = await service.preview(ForeignFormat.hevy, hevyKg);
    expect(again.createdCount, 0);
    final result = await service.save(again);
    expect(result.addedWorkouts, 0);
    expect(result.updatedWorkouts, 2);
    expect(await counts(), once);
  });

  test('a picked exercise is used for the name', () async {
    const own = Exercise(id: 'mine', name: 'Front Lever', isCustom: true);
    await exercises.saveCustom(own);
    final import = await service.preview(
      ForeignFormat.hevy,
      hevyKg,
      picked: {'Plank': 'mine'},
    );
    await service.save(import);
    final saved = (await WorkoutRepository(db).find(import.workouts.first.id))!;
    expect(saved.exercises[1].exerciseId, 'mine');
    expect(
      (await exercises.all()).containsKey(importedExerciseId('Plank')),
      isFalse,
    );
  });

  test('pounds in a file without a unit are converted', () async {
    final import = await service.preview(
      ForeignFormat.strong,
      strongOld,
      assumedUnit: ForeignWeightUnit.lb,
    );
    await service.save(import);
    final deadlift = (await WorkoutRepository(
      db,
    ).find(import.workouts.last.id))!.exercises.single.sets.single;
    expect(deadlift.weight, closeTo(142.882, 0.001));
  });
}

typedef AppBackupCounts = ({int workouts, int sets, int exercises, int notes});
