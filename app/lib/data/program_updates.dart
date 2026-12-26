import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/builtin/built_in_program.dart';
import '../domain/builtin/former_exercises.dart';
import '../domain/model/program.dart';
import '../domain/plan/update/exercise_refresh.dart';
import '../domain/plan/update/kept_versions.dart';
import '../domain/plan/update/program_update.dart';
import '../domain/plan/update/program_version.dart';
import '../domain/plan/update/update_selection.dart';
import 'built_in_programs.dart';
import 'db/app_database.dart';
import 'exercise_repository.dart';
import 'former_id_move.dart';
import 'program_repository.dart';
import 'providers.dart';

/// The built-in programs the app has a newer version of than the lifter's
/// copy is, by the id the copy is stored under.
final programUpdatesProvider = FutureProvider<Map<String, BuiltInProgram>>((
  ref,
) async {
  final index = await ref.watch(builtInIndexProvider.future);
  final owned = await ref.watch(ownedBuiltInProvider.future);
  return {
    for (final entry in index.programs)
      if (owned[entry.id]?.program case final copy?
          when isNewerVersion(entry.version, than: copy.version))
        copy.id: entry,
  };
});

/// The new versions the lifter turned down.
final keptVersionsProvider = FutureProvider<KeptVersions>((ref) async {
  ref.watch(dataEpochProvider);
  final settings = await ref.watch(settingsRepositoryProvider).all();
  return KeptVersions.of(settings[KeptVersions.settingKey]);
});

final programUpdateServiceProvider = Provider(
  (ref) => ProgramUpdateService(
    ref.watch(databaseProvider),
    ref.watch(programRepositoryProvider),
    ref.watch(exerciseRepositoryProvider),
    former: () => ref.read(formerExercisesProvider.future),
  ),
);

/// Brings a newer version of a program into the lifter's copy of it, once
/// they said so.
class ProgramUpdateService {
  ProgramUpdateService(
    this._db,
    this._programs,
    this._exercises, {
    required this._former,
  });

  final AppDatabase _db;
  final ProgramRepository _programs;
  final ExerciseRepository _exercises;

  /// What earlier versions of the programs said about their exercises.
  final Future<FormerExercises> Function() _former;

  /// What [latest] would do to the copy stored under [programId] when the
  /// lifter takes [selection] of it; `null` when there is no such copy, or
  /// it is no older. Writes nothing.
  Future<ProgramUpdate?> plan(
    String programId,
    Program latest, {
    UpdateSelection selection = const UpdateSelection(),
  }) async {
    final copy = await _programs.forEditing(programId);
    if (copy == null ||
        !isNewerVersion(latest.version, than: copy.program.version)) {
      return null;
    }
    return planProgramUpdate(
      stored: copy.program,
      original: copy.imported,
      latest: latest,
      swaps: copy.changes,
      known: await _exercises.all(),
      former: await _former(),
      cycle: copy.cycle,
      selection: selection,
      others: [
        for (final entry in await _programs.library())
          if (entry.program.id != programId)
            if (await _programs.forEditing(entry.program.id) case final other?)
              (program: other.program, swaps: other.changes),
      ],
    );
  }

  /// Updates the copy and says whether it did. It does not when there is
  /// nothing to update any more, or when the lifter would now lose edits
  /// they were not told about: they agreed to [agreed]. [selection] is what
  /// they left out of it.
  ///
  /// Exercises the app does not know yet are added. Those it knows take the
  /// new name, video, note and substitutions where nobody changed what an
  /// earlier version brought (see [refreshedExercises]). What was logged
  /// under a former id of an exercise is found under its new one.
  Future<bool> apply(
    String programId,
    Program latest, {
    required ProgramUpdateKind agreed,
    UpdateSelection selection = const UpdateSelection(),
  }) => _db.transaction(() async {
    final update = await plan(programId, latest, selection: selection);
    if (update == null) return false;
    if (update.kind == ProgramUpdateKind.losesEdits && update.kind != agreed) {
      return false;
    }
    final known = await _exercises.all();
    await _exercises.saveAll([
      for (final exercise in latest.exercises)
        if (!known.containsKey(exercise.id)) exercise,
      for (final refresh in update.exercises) refresh.to,
    ]);
    await _programs.saveUpdated(
      update.program,
      original: update.original,
      changes: update.swaps,
    );
    final move = FormerIdMove(_db);
    await move.into(latest.exercises, known: known, former: await _former());
    await move.ofSlots(update.formerSlots, programId: programId);
    return true;
  });
}
