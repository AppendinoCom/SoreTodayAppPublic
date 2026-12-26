import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../domain/builtin/former_exercises.dart';
import '../domain/builtin/routine_folder_copy.dart';
import '../domain/model/exercise.dart';
import '../domain/model/program.dart';
import 'built_in_programs.dart';
import 'db/app_database.dart';
import 'exercise_repository.dart';
import 'former_id_move.dart';
import 'providers.dart';
import 'routine_folder_providers.dart';
import 'routine_folder_repository.dart';
import 'routine_providers.dart';
import 'routine_repository.dart';

final builtInRoutineServiceProvider = Provider(
  (ref) => BuiltInRoutineService(
    ref.watch(databaseProvider),
    ref.watch(routineRepositoryProvider),
    ref.watch(routineFolderRepositoryProvider),
    ref.watch(exerciseRepositoryProvider),
    former: () => ref.read(formerExercisesProvider.future),
  ),
);

/// Makes the catalogue's folders of routines the lifter's own, a whole
/// folder or one routine of it. Each time is a new copy: what the lifter
/// has already, the exercises included, stays as it is.
class BuiltInRoutineService {
  BuiltInRoutineService(
    this._db,
    this._routines,
    this._folders,
    this._exercises, {
    required this._former,
    String Function()? newId,
  }) : _newId = newId ?? const Uuid().v7;

  final AppDatabase _db;
  final RoutineRepository _routines;
  final RoutineFolderRepository _folders;
  final ExerciseRepository _exercises;
  final String Function() _newId;

  /// What earlier versions of the programs said about their exercises.
  final Future<FormerExercises> Function() _former;

  /// Adds [source] as a folder after the lifter's own, its routines after
  /// theirs. Returns the id of the new folder.
  Future<String> addFolder(Program source, {required DateTime at}) =>
      _db.transaction(() async {
        final copy = copyOfRoutineFolder(
          source,
          folderNames: [
            for (final folder in await _folders.folders()) folder.name,
          ],
          newId: _newId,
        );
        await _saveUnknown(source.exercises);
        await _folders.create(copy.folder.id, copy.folder.name, at: at);
        for (final routine in copy.routines) {
          await _routines.save(routine, at: at, folderId: copy.folder.id);
        }
        return copy.folder.id;
      });

  /// Adds only the routine [dayId] of [source], in no folder. Returns the
  /// id of the new routine.
  Future<String> addRoutine(
    Program source,
    String dayId, {
    required DateTime at,
  }) => _db.transaction(() async {
    final routine = copyOfFolderRoutine(
      source,
      dayId,
      routineNames: [
        for (final each in await _routines.all())
          if (each.folderId == null) each.routine.name,
      ],
      newId: _newId,
    );
    await _saveUnknown(exercisesOfRoutine(routine, source));
    await _routines.save(routine, at: at);
    return routine.id;
  });

  /// Writes those of [exercises] the app does not know yet. One it knows
  /// keeps what it says; the routines say for themselves what differs.
  /// What was logged under a former id of one is found under today's.
  Future<void> _saveUnknown(Iterable<Exercise> exercises) async {
    final known = await _exercises.all();
    await _exercises.saveAll([
      for (final exercise in exercises)
        if (!known.containsKey(exercise.id)) exercise,
    ]);
    await FormerIdMove(_db)
        .into(exercises, known: known, former: await _former());
  }
}
