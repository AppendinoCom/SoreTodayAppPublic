import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/export/app_backup.dart';
import '../domain/export/plan_file.dart';
import 'db/app_database.dart';
import 'exercise_repository.dart';
import 'program_repository.dart';
import 'providers.dart';
import 'routine_folder_providers.dart';
import 'routine_folder_repository.dart';
import 'routine_providers.dart';
import 'routine_repository.dart';

final planShareServiceProvider = Provider(
  (ref) => PlanShareService(
    ref.watch(databaseProvider),
    ref.watch(exerciseRepositoryProvider),
    ref.watch(routineRepositoryProvider),
    ref.watch(programRepositoryProvider),
    ref.watch(routineFolderRepositoryProvider),
  ),
);

/// What taking in a plan file changed.
class PlanMergeResult {
  const PlanMergeResult({
    required this.addedRoutines,
    required this.updatedRoutines,
    required this.addedPrograms,
    required this.updatedPrograms,
    required this.addedExercises,
  });

  final int addedRoutines;
  final int updatedRoutines;
  final int addedPrograms;
  final int updatedPrograms;
  final int addedExercises;

  int get added => addedRoutines + addedPrograms;
  int get updated => updatedRoutines + updatedPrograms;
}

/// Thrown when a routine or program to share is gone.
class NothingToShare implements Exception {
  const NothingToShare();
}

/// Puts the folders of [plan] up (a folder already here keeps its place and
/// takes the file's name) and files its routines in them.
extension on PlanShareService {
  Future<void> _file(PlanFile plan, {required DateTime at}) async {
    if (plan.routineFolders.isEmpty) return;
    final here = {
      for (final folder in await _folders.folders()) folder.id: folder,
    };
    for (final folder in plan.routineFolders) {
      final known = here[folder.id];
      if (known == null) {
        await _folders.create(folder.id, folder.name, at: at);
      } else if (known.name != folder.name) {
        await _folders.rename(folder.id, folder.name, at: at);
      }
    }
    var shelf = await _folders.shelf();
    for (final entry in plan.routines) {
      final folderId = entry.folderId;
      if (folderId == null || shelf.folderOf(entry.routine.id) == folderId) {
        continue;
      }
      shelf = shelf.moveToFolder(entry.routine.id, folderId);
    }
    await _folders.save(shelf);
  }
}

/// Makes plan files of the lifter's routines and programs and takes such
/// files in.
class PlanShareService {
  PlanShareService(
    this._db,
    this._exercises,
    this._routines,
    this._programs,
    this._folders,
  );

  final AppDatabase _db;
  final ExerciseRepository _exercises;
  final RoutineRepository _routines;
  final ProgramRepository _programs;
  final RoutineFolderRepository _folders;

  /// A file of the routines of [ids], in the lifter's order.
  Future<PlanFile> routinesFile(Set<String> ids, {required DateTime at}) async {
    final routines = [
      for (final stored in await _routines.all())
        if (ids.contains(stored.routine.id))
          RoutineBackup(
            routine: stored.routine,
            createdAt: stored.createdAt,
            updatedAt: stored.updatedAt,
          ),
    ];
    if (routines.isEmpty) throw const NothingToShare();
    return routinesPlan(routines, await _exercises.all(), at: at);
  }

  /// A file of the program [programId], as the lifter has edited it.
  Future<PlanFile> programFile(String programId, {required DateTime at}) async {
    final stored = (await _programs.library())
        .where((entry) => entry.program.id == programId)
        .firstOrNull;
    if (stored == null) throw const NothingToShare();
    return programPlan(stored.program, await _exercises.all(), at: at);
  }

  /// Writes [plan] into [directory] and returns the file.
  Future<File> writeFile(PlanFile plan, Directory directory) =>
      File('${directory.path}/${planFileName(plan)}')
          .writeAsString(encodePlanFile(plan), flush: true);

  /// Takes [plan] in next to what is here: a routine or program with the
  /// same id is updated to the file's, one that is new is added, and
  /// nothing else changes. An exercise the lifter already has keeps what
  /// they made of it.
  Future<PlanMergeResult> merge(PlanFile plan, {required DateTime at}) =>
      _db.transaction(() async {
        final known = await _exercises.all();
        final newExercises = [
          for (final exercise in plan.exercises)
            if (!known.containsKey(exercise.id)) exercise,
        ];
        await _exercises.restoreAll(newExercises);
        final routineIds = {
          for (final stored in await _routines.all()) stored.routine.id,
        };
        for (final entry in plan.routines) {
          await _routines.save(entry.routine, at: at);
        }
        await _file(plan, at: at);
        final programIds = {
          for (final stored in await _programs.library()) stored.program.id,
        };
        for (final entry in plan.programs) {
          await _programs.save(entry.program);
        }
        int count(
          Iterable<String> ids,
          Set<String> known, {
          required bool isNew,
        }) => ids.where((id) => known.contains(id) != isNew).length;
        final routines = [for (final e in plan.routines) e.routine.id];
        final programs = [for (final e in plan.programs) e.program.id];
        return PlanMergeResult(
          addedRoutines: count(routines, routineIds, isNew: true),
          updatedRoutines: count(routines, routineIds, isNew: false),
          addedPrograms: count(programs, programIds, isNew: true),
          updatedPrograms: count(programs, programIds, isNew: false),
          addedExercises: newExercises.length,
        );
      });
}
