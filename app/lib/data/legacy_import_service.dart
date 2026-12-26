import 'dart:convert';

import '../domain/legacy/legacy_history_importer.dart';
import 'db/app_database.dart';
import 'exercise_repository.dart';
import 'program_repository.dart';
import 'workout_repository.dart';

/// What an import of a SoreToday v2 export brought in.
class LegacyImportSummary {
  const LegacyImportSummary({
    required this.programName,
    required this.workoutCount,
    required this.setCount,
    required this.noteCount,
    required this.warnings,
  });

  final String programName;
  final int workoutCount;
  final int setCount;
  final int noteCount;
  final List<String> warnings;
}

/// Thrown when a file is not a SoreToday v2 export.
class NotALegacyExport implements Exception {
  const NotALegacyExport();
}

/// Takes a SoreToday v2 export ("Export progress") into the database and
/// makes its program the one the lifter follows. Importing the same file
/// again changes nothing.
class LegacyImportService {
  LegacyImportService(
    this._db,
    this._exercises,
    this._programs,
    this._workouts,
  );

  final AppDatabase _db;
  final ExerciseRepository _exercises;
  final ProgramRepository _programs;
  final WorkoutRepository _workouts;

  Future<LegacyImportSummary> importExport(
    String source, {
    required DateTime at,
  }) async {
    final history = _convert(source);
    final program = history.program;
    await _db.transaction(() async {
      await _exercises.saveAll(program.exercises);
      await _programs.save(program);
      await _programs.activate(program.id, cycle: history.cycle, at: at);
      await _programs.replaceChanges(program.id, history.changes);
      await _workouts.saveAll(history.workouts);
      await _exercises.saveNotes(history.notes);
      await _exercises.saveProgressResets(history.progressResets);
    });
    return LegacyImportSummary(
      programName: program.name,
      workoutCount: history.workouts.length,
      setCount: history.workouts
          .expand((workout) => workout.exercises)
          .fold(0, (count, exercise) => count + exercise.sets.length),
      noteCount: history.notes.length,
      warnings: history.warnings,
    );
  }

  LegacyHistory _convert(String source) {
    try {
      final Object? json = jsonDecode(source);
      if (json is! Map<String, Object?> || json['program'] is! Map) {
        throw const NotALegacyExport();
      }
      return importLegacyExport(json);
    } on FormatException {
      throw const NotALegacyExport();
    } on TypeError {
      // A JSON file of another shape.
      throw const NotALegacyExport();
    }
  }
}
