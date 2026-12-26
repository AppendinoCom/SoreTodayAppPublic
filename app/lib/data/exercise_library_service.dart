import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/cardio/cardio_catalogue.dart';
import '../domain/library/exercise_library.dart';
import '../domain/import/foreign_names.dart';
import '../domain/library/exercise_matching.dart';
import '../domain/library/exercise_names.dart';
import '../domain/library/library_seed.dart';
import 'db/app_database.dart';
import 'exercise_repository.dart';
import 'settings_repository.dart';

/// The library file bundled with the app.
const exerciseLibraryAsset = 'assets/library/exercises.json';

/// The setting that holds the library version the database was last
/// brought up to. It says something about this database only, so it is
/// no part of a backup.
const libraryVersionKey = 'library.version';

/// Reads the text of the bundled library; a test puts its own here.
final libraryTextProvider = Provider<Future<String> Function()>(
  (ref) =>
      () => rootBundle.loadString(exerciseLibraryAsset),
);

/// The bundled exercise library, read once, with the means to find an
/// exercise in it by name.
final exerciseLibraryProvider = FutureProvider<LibraryMatcher>(
  (ref) async => LibraryMatcher(
    withCardioEntries(
      decodeExerciseLibrary(await ref.watch(libraryTextProvider)()),
    ),
  ),
);

/// The names decided by hand, bundled with the app.
const exerciseLinksAsset = 'assets/library/exercise_links.json';

/// Reads the text of the names decided by hand; a test puts its own here.
final exerciseLinksTextProvider = Provider<Future<String> Function()>(
  (ref) =>
      () => rootBundle.loadString(exerciseLinksAsset),
);

/// The surest way the app has to find a library exercise by a name: the
/// names decided by hand, then the names other apps write, then the
/// library's own names. Without the names file it goes on without them.
final exerciseNameMatcherProvider = FutureProvider<ExerciseNameMatcher>((
  ref,
) async {
  final matcher = await ref.watch(exerciseLibraryProvider.future);
  var links = const <String, ExerciseLink>{};
  try {
    links = decodeExerciseLinks(await ref.watch(exerciseLinksTextProvider)());
  } on Object catch (error) {
    debugPrint('Exercise names not read: $error');
  }
  return ExerciseNameMatcher(
    matcher,
    links: links,
    fallback: ForeignNameMatcher(matcher).match,
  );
});

/// Keeps the exercises of the database in step with the bundled library.
class ExerciseLibraryService {
  ExerciseLibraryService(
    this._db,
    this._exercises,
    this._settings,
    this._library, {
    this._names,
  });

  final AppDatabase _db;
  final ExerciseRepository _exercises;
  final SettingsRepository _settings;
  final Future<LibraryMatcher> Function() _library;

  /// How a program's exercise is found in the library by its name; the
  /// library's own names when not given.
  final Future<ExerciseNameMatcher> Function()? _names;

  /// Brings the library into the database: all of it on the first start,
  /// when the bundled version is another one than last time, and when the
  /// library is gone (after "delete everything"); otherwise only what a
  /// program's exercises can newly take from it. `true` when anything was
  /// written.
  Future<bool> sync() async {
    final library = await _library();
    final names = await _names?.call();
    final version = library.library.version;
    return _db.transaction(() async {
      final seen = (await _settings.all())[libraryVersionKey];
      final refresh = seen != version || !await _exercises.hasLibrary();
      final known = refresh
          ? (await _exercises.all()).values
          : await _exercises.broughtByPrograms();
      final changed = librarySeed(
        known,
        library,
        refresh: refresh,
        matchName: names?.match,
        isMispaired: names?.isMispaired,
      );
      await _exercises.restoreAll(changed);
      if (seen != version) await _settings.put(libraryVersionKey, version);
      return changed.isNotEmpty;
    });
  }

  /// [sync] for the start of the app: a library that cannot be read must
  /// not keep the lifter from their training.
  Future<bool> syncQuietly() async {
    try {
      return await sync();
    } on Object catch (error) {
      debugPrint('Exercise library not brought in: $error');
      return false;
    }
  }
}
