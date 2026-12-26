// Builds the bundled exercise library, assets/library/exercises.json, from
// its source, tool/library/exercises.json. Run it in app/ after a change of
// the source:
//
//   dart run tool/build_exercise_library.dart
//
// The version follows the content; the app brings the library up to date
// when it sees a new one.
import 'dart:io';

import 'library/library_source.dart';

void main() {
  final entries = readLibrarySource();
  final mistakes = libraryMistakes(entries);
  if (mistakes.isNotEmpty) {
    mistakes.forEach(stderr.writeln);
    exitCode = 65;
    return;
  }
  final library = libraryOf(entries);
  File(libraryAssetFile).writeAsStringSync(libraryAssetOf(library));
  stdout.writeln(
    '${library.entries.length} exercises, version ${library.version} '
    '-> $libraryAssetFile',
  );
}
