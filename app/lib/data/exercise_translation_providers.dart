import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/library/exercise_translation.dart';
import '../domain/model/exercise.dart';
import '../domain/settings/app_language.dart';
import 'exercise_library_service.dart';
import 'language_providers.dart';

/// Reads a file of the bundled library; a test puts its own here.
final libraryFileProvider = Provider<Future<String> Function(String path)>(
  (ref) => rootBundle.loadString,
);

/// The names of the library's exercises in the app's language; empty in
/// English, which the library itself is in.
final exerciseNamesProvider = FutureProvider<Map<String, String>>(
  (ref) async => await _translated(ref, 'names', decodeExerciseNames) ?? {},
);

final _exerciseStepsProvider = FutureProvider<Map<String, List<String>>>(
  (ref) async => await _translated(ref, 'steps', decodeExerciseSteps) ?? {},
);

/// How to do an exercise, in the app's language where the steps are the
/// library's.
final shownStepsProvider = Provider.autoDispose.family<List<String>, Exercise>((
  ref,
  exercise,
) {
  final id = exercise.libraryId;
  final translated = ref.watch(_exerciseStepsProvider).value?[id];
  if (translated == null) return exercise.instructions;
  final library = ref.watch(exerciseLibraryProvider).value?.library;
  return shownStepsOf(
    exercise,
    english: library?.byId[id]?.steps,
    translated: translated,
  );
});

/// The file of [kind] in the app's language; `null` in English and for a
/// file that cannot be read, which leaves the exercises in English.
Future<T?> _translated<T>(
  Ref ref,
  String kind,
  T Function(String text) decode,
) async {
  final language = ref.watch(appLanguageProvider);
  if (language == AppLanguage.en) return null;
  final read = ref.watch(libraryFileProvider);
  try {
    return decode(await read('assets/library/$kind/${language.code}.json'));
  } on Object catch (error) {
    debugPrint('Exercise $kind not read in ${language.code}: $error');
    return null;
  }
}
