import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/builtin/built_in_program.dart';
import 'package:soretoday/domain/builtin/former_exercises.dart';
import 'package:soretoday/domain/builtin/program_categories.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/program_file.dart';

/// Every plan of `assets/programs`: its file reads, says what the index says
/// and trains exercises the app knows. Run it after adding one
/// (docs/PROGRAM_CATALOG.md).
void main() {
  final library = decodeExerciseLibrary(
    File('assets/library/exercises.json').readAsStringSync(),
  );

  for (final collection in builtInCollections) {
    final index = BuiltInIndex.fromJson(
      jsonDecode(File('$collection/$builtInIndexFile').readAsStringSync())
          as Map<String, Object?>,
      collection: collection,
    );

    test('$collection lists every file once', () {
      final files = {
        for (final file in Directory(collection).listSync().whereType<File>())
          file.uri.pathSegments.last,
      }..removeAll([builtInIndexFile, formerExercisesFile]);
      expect(index.entries.map((entry) => entry.file), unorderedEquals(files));
    });

    for (final entry in index.entries) {
      test('${entry.name} is whole', () {
        final program = decodeProgramFile(File(entry.asset).readAsStringSync());
        expect((program.id, program.name), (entry.id, entry.name));
        expect(program.version, entry.version);
        expect(program.weeks, hasLength(entry.weekCount));
        expect(entry.categories.visibility, ProgramVisibility.everyone);
        expect(entry.summary, isNotEmpty);

        final exercises = {
          for (final exercise in program.exercises) exercise.id: exercise,
        };
        for (final day in program.days) {
          for (final slot in day.slots) {
            expect(exercises, contains(slot.exerciseId), reason: day.name);
          }
        }
        for (final exercise in program.exercises) {
          final libraryId = exercise.libraryId;
          if (libraryId != null) {
            expect(library.byId, contains(libraryId), reason: exercise.name);
          }
        }
      });
    }
  }
}
