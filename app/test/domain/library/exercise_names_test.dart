import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/builtin/built_in_program.dart';
import 'package:soretoday/domain/builtin/former_exercises.dart';
import 'package:soretoday/domain/import/foreign_names.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/exercise_matching.dart';
import 'package:soretoday/domain/library/exercise_names.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/program_file.dart';

LibraryMatcher _small() => LibraryMatcher(
  ExerciseLibrary(
    version: 't',
    entries: const [
      LibraryEntry(id: '1', name: 'Dumbbell Incline Curl'),
      LibraryEntry(id: '2', name: 'Cable Pushdown'),
      LibraryEntry(id: '3', name: 'Machine Seated Leg Curl'),
    ],
  ),
);

final _library = LibraryMatcher(
  decodeExerciseLibrary(
    File('assets/library/exercises.json').readAsStringSync(),
  ),
);
final _links = decodeExerciseLinks(
  File('assets/library/exercise_links.json').readAsStringSync(),
);
final _names = ExerciseNameMatcher(
  _library,
  links: _links,
  fallback: ForeignNameMatcher(_library).match,
);

/// The program files of every built-in collection; a public release has no
/// folder of the owner's.
final _builtInFiles = [
  for (final collection in builtInCollections.where(
    (folder) => Directory(folder).existsSync(),
  ))
    for (final file in Directory(collection).listSync())
      if (file.path.endsWith('.json') &&
          !file.path.endsWith(builtInIndexFile) &&
          !file.path.endsWith(formerExercisesFile))
        file.path,
];

List<Exercise> _builtIn(String path) =>
    decodeProgramFile(File(path).readAsStringSync()).exercises;

void main() {
  group('ExerciseNameMatcher', () {
    test('a name decided by hand wins, in any spelling', () {
      final names = ExerciseNameMatcher(
        _small(),
        links: const {'Seated Hamstring Curl': ExerciseLink('3')},
      );
      expect(names.match('Seated Hamstring Curl')?.id, '3');
      expect(names.match('seated hamstring curls')?.id, '3');
    });

    test('"none fits" decided by hand ends the search', () {
      final names = ExerciseNameMatcher(
        _small(),
        links: const {'Incline DB Curl': ExerciseLink.none()},
      );
      expect(names.match('Incline DB Curl'), isNull);
      expect(_small().match('Incline DB Curl')?.id, '1');
    });

    test('other names go to the fallback, the library by default', () {
      expect(ExerciseNameMatcher(_small()).match('Incline DB Curl')?.id, '1');
      final names = ExerciseNameMatcher(
        _small(),
        fallback: (name) =>
            name == 'Rope Pushdown' ? _small().library.byId['2'] : null,
      );
      expect(names.match('Rope Pushdown')?.id, '2');
      expect(names.match('Incline DB Curl'), isNull);
    });

    test('is read with what was decided before', () {
      final links = decodeExerciseLinks(
        '{"A": "1", "B": null, "C": {"is": "2", "was": "1"},'
        ' "D": {"is": null, "was": "3"}}',
      );
      expect(
        [for (final link in links.values) (link.id, link.was)],
        [('1', null), (null, null), ('2', '1'), (null, '3')],
      );
    });

    test('what a name was wrongly taken for before is known', () {
      final names = ExerciseNameMatcher(
        _small(),
        links: const {'Seated Hamstring Curl': ExerciseLink('3', was: '2')},
      );
      Exercise curl(String? id) =>
          Exercise(id: 'c', name: 'Seated Hamstring Curl', libraryId: id);
      expect(names.isMispaired(curl('2')), isTrue);
      expect(names.isMispaired(curl('3')), isFalse);
      expect(names.isMispaired(curl('1')), isFalse);
      expect(names.isMispaired(curl(null)), isFalse);
    });

    test('a name of no words matches nothing', () {
      expect(ExerciseNameMatcher(_small()).match('  ()  '), isNull);
    });
  });

  group('the names file', () {
    test('every id it names is in the library', () {
      for (final MapEntry(key: name, value: link) in _links.entries) {
        for (final id in [link.id, link.was].nonNulls) {
          expect(_library.library.byId, contains(id), reason: name);
        }
        expect(link.was, isNot(link.id ?? ''), reason: name);
      }
    });

    test('no two spellings of one name are decided differently', () {
      final byKey = <String, (String?, String?)>{};
      for (final MapEntry(:key, value: link) in _links.entries) {
        final decided = (link.id, link.was);
        final first = byKey.putIfAbsent(matchKey(key), () => decided);
        expect(first, decided, reason: key);
      }
    });
  });

  group('real program names', () {
    test('every built-in exercise is found where the build put it', () {
      for (final file in _builtInFiles) {
        for (final exercise in _builtIn(file)) {
          expect(
            _names.match(exercise.name)?.id,
            exercise.libraryId,
            reason: '$file: ${exercise.name}',
          );
        }
      }
    });

    test('names with spellings of their own find their exercise', () {
      String? name(String of) => _names.match(of)?.name;
      expect(name('Triceps Pressdown'), 'Cable Pushdown');
      expect(name('Leg Press'), isNotNull);
      expect(name('Seated Hamstring Curl'), isNotNull);
      expect(name('Flat DB Press (Heavy)'), name('Flat DB Press'));
    });
  });
}
