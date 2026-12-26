import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/import/foreign_history.dart';
import '../domain/import/foreign_import.dart';
import '../domain/import/foreign_names.dart';
import '../domain/import/foreign_reader.dart';
import '../domain/library/exercise_matching.dart';
import 'db/app_database.dart';
import 'exercise_library_service.dart';
import 'exercise_repository.dart';
import 'providers.dart';
import 'workout_repository.dart';

final foreignImportServiceProvider = Provider(
  (ref) => ForeignImportService(
    ref.watch(databaseProvider),
    ref.watch(exerciseRepositoryProvider),
    ref.watch(workoutRepositoryProvider),
    () => ref.read(exerciseLibraryProvider.future),
  ),
);

/// What an import of another app's history wrote.
class ForeignImportResult {
  const ForeignImportResult({
    required this.format,
    required this.addedWorkouts,
    required this.updatedWorkouts,
    required this.setCount,
    required this.createdExercises,
    required this.noteCount,
  });

  final ForeignFormat format;

  /// Workouts that were not here before.
  final int addedWorkouts;

  /// Workouts an earlier import of the same file had brought, written
  /// again as the file has them.
  final int updatedWorkouts;
  final int setCount;
  final int createdExercises;
  final int noteCount;
}

/// Takes the history of Hevy, Strong, FitNotes or Fitbod into the database: first
/// as a preview that writes nothing, then for real.
class ForeignImportService {
  ForeignImportService(
    this._db,
    this._exercises,
    this._workouts,
    this._library,
  );

  final AppDatabase _db;
  final ExerciseRepository _exercises;
  final WorkoutRepository _workouts;
  final Future<LibraryMatcher> Function() _library;

  /// Reads [text] as an export of [format] and works out what taking it
  /// in would bring, with the exercises the lifter [picked] for names.
  /// Workouts that are nothing but a walk come only with [includeWalks].
  /// Throws a [ForeignFileException] for a file that is not that export.
  Future<ForeignImport> preview(
    ForeignFormat format,
    String text, {
    ForeignWeightUnit assumedUnit = ForeignWeightUnit.kg,
    Map<String, String> picked = const {},
    bool includeWalks = false,
  }) async {
    final history = readForeignHistory(format, text, assumedUnit: assumedUnit);
    return convertForeignHistory(
      includeWalks ? history : history.withoutWalks(),
      matcher: ForeignNameMatcher(await _library()),
      existing: await _exercises.all(),
      picked: picked,
    );
  }

  /// Writes what [import] brings. Taking the same file in again writes its
  /// workouts over the ones it brought before and adds nothing.
  Future<ForeignImportResult> save(ForeignImport import) =>
      _db.transaction(() async {
        final ids = [for (final workout in import.workouts) workout.id];
        final known =
            await (_db.selectOnly(_db.workouts)
                  ..addColumns([_db.workouts.id])
                  ..where(_db.workouts.id.isIn(ids)))
                .map((row) => row.read(_db.workouts.id)!)
                .get();
        await _exercises.restoreAll([
          ...import.names.libraryExercises,
          ...import.names.newExercises,
        ]);
        await _workouts.saveAll(import.workouts);
        await _exercises.saveNotes(import.notes);
        return ForeignImportResult(
          format: import.format,
          addedWorkouts: ids.length - known.length,
          updatedWorkouts: known.length,
          setCount: import.setCount,
          createdExercises: import.createdCount,
          noteCount: import.notes.length,
        );
      });
}
