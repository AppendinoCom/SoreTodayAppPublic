import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/builtin/built_in_program.dart';
import '../domain/builtin/former_exercises.dart';
import '../domain/model/program.dart';
import '../domain/plan/update/pinned_defaults.dart';
import '../domain/program_file.dart';
import 'db/app_database.dart';
import 'exercise_repository.dart';
import 'former_id_move.dart';
import 'program_repository.dart';
import 'providers.dart';

/// Reads a file of the built-in programs by its asset path; a test puts
/// its own here.
final builtInProgramTextProvider = Provider<Future<String> Function(String)>(
  (ref) => _readAsset,
);

/// The text of a bundled file, decoded here: `loadString` hands a large
/// file to another isolate, which buys nothing for a few hundred
/// kilobytes read once.
Future<String> _readAsset(String asset) async {
  final data = await rootBundle.load(asset);
  return utf8.decode(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  );
}

/// The built-in programs of every collection. A collection without an
/// index has no programs: a folder can be left out without touching the
/// app.
final builtInIndexProvider = FutureProvider<BuiltInIndex>((ref) async {
  final read = ref.watch(builtInProgramTextProvider);
  final indexes = <BuiltInIndex>[];
  for (final collection in builtInCollections) {
    final String text;
    try {
      text = await read('$collection/$builtInIndexFile');
    } on FlutterError {
      continue;
    }
    indexes.add(
      BuiltInIndex.fromJson(
        jsonDecode(text) as Map<String, Object?>,
        collection: collection,
      ),
    );
  }
  return BuiltInIndex.merged(indexes);
});

/// One built-in program by its asset path, read when it is first asked for.
final builtInProgramProvider = FutureProvider.family<Program, String>(
  (ref, asset) async =>
      decodeProgramFile(await ref.watch(builtInProgramTextProvider)(asset)),
);

/// What earlier versions of the built-in programs said about their
/// exercises; a collection none of whose programs changed has no such file.
final formerExercisesProvider = FutureProvider<FormerExercises>((ref) async {
  final read = ref.watch(builtInProgramTextProvider);
  final files = <FormerExercises>[];
  for (final collection in builtInCollections) {
    try {
      files.add(
        FormerExercises.decode(await read('$collection/$formerExercisesFile')),
      );
    } on FlutterError {
      continue;
    }
  }
  return const FormerExercises().merged(files);
});

/// The lifter's copy of each built-in program they have, by the built-in
/// program's id. A copy brought in from the old app counts: it carries
/// the same id, or one of the program's former ids.
final ownedBuiltInProvider = FutureProvider<Map<String, StoredProgram>>((
  ref,
) async {
  ref.watch(dataEpochProvider);
  final index = await ref.watch(builtInIndexProvider.future);
  final stored = {
    for (final entry in await ref.watch(programRepositoryProvider).library())
      entry.program.id: entry,
  };
  return {
    for (final program in index.programs)
      program.id: ?stored[ownedCopyOf(program, stored.keys)],
  };
});

final builtInProgramServiceProvider = Provider(
  (ref) => BuiltInProgramService(
    ref.watch(databaseProvider),
    ref.watch(programRepositoryProvider),
    ref.watch(exerciseRepositoryProvider),
    former: () => ref.read(formerExercisesProvider.future),
  ),
);

/// What adding a built-in program did.
enum BuiltInAdded {
  /// Stored and made the program to follow.
  started,

  /// Stored next to the program the lifter follows.
  added,

  /// The lifter already had it; nothing was written.
  alreadyOwned,
}

/// Makes a built-in program the lifter's own.
class BuiltInProgramService {
  BuiltInProgramService(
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

  /// Stores [program] under its own id, as a program brought in: the
  /// lifter edits that copy, and it can go back to the built-in version.
  /// Of its exercises only those the app does not know yet are written,
  /// so an exercise from an earlier import keeps what the lifter set on
  /// it; where this program says otherwise about one, its slots say so
  /// themselves. A lifter who follows no program starts it at once; one
  /// who has the program already (under any of [ids]) keeps it and its
  /// run. What was logged under a former id of one of its exercises is
  /// found under the one of today.
  Future<BuiltInAdded> add(
    Program program, {
    required Set<String> ids,
    required DateTime at,
  }) => _db.transaction(() async {
    final stored = await _programs.library();
    if (stored.any((entry) => ids.contains(entry.program.id))) {
      return BuiltInAdded.alreadyOwned;
    }
    final known = await _exercises.all();
    await _exercises.saveAll([
      for (final exercise in program.exercises)
        if (!known.containsKey(exercise.id)) exercise,
    ]);
    await _programs.save(withPinnedDefaults(program, known));
    await FormerIdMove(_db)
        .into(program.exercises, known: known, former: await _former());
    if (await _programs.activeRun() != null) return BuiltInAdded.added;
    await _programs.switchTo(program.id, at: at);
    return BuiltInAdded.started;
  });
}
