import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/equipment.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';

import '../../../tool/library/library_source.dart';

const _steps = ['Hang from the bar.', 'Pull yourself up.', 'Lower yourself.'];

LibraryEntry _entry({
  String id = '0652',
  String name = 'Pull-Up',
  List<String> muscles = const [Muscle.lats],
  List<String> secondary = const [Muscle.biceps],
  List<String> equipment = const [Equipment.bodyweight, Equipment.pullUpBar],
  List<String> steps = _steps,
}) => LibraryEntry(
  id: id,
  name: name,
  primaryMuscles: muscles,
  secondaryMuscles: secondary,
  equipment: equipment,
  steps: steps,
);

void main() {
  group('the source', () {
    final source = readLibrarySource();

    test('has no mistake', () => expect(libraryMistakes(source), isEmpty));

    test('is what the app bundles', () {
      expect(
        File(libraryAssetFile).readAsStringSync() ==
            libraryAssetOf(libraryOf(source)),
        isTrue,
        reason: 'run: dart run tool/build_exercise_library.dart',
      );
    });

    test('arms that stay straight lend no biceps', () {
      final straight = RegExp(
        'straight arm|front raise|forward raise|lateral raise|side raise|'
        'around world|iron cross',
        caseSensitive: false,
      );
      expect([
        for (final entry in source)
          if (straight.hasMatch(entry.name) &&
              entry.secondaryMuscles.contains(Muscle.biceps))
            entry.name,
      ], isEmpty);
    });
  });

  group('a mistake is found:', () {
    void finds(String what, LibraryEntry entry) => test(
      what,
      () => expect(libraryMistakes([entry]).single, contains(what)),
    );

    test('none in a good one', () {
      expect(libraryMistakes([_entry()]), isEmpty);
    });
    finds('no muscle', _entry(muscles: const []));
    finds('unknown muscle', _entry(secondary: const ['Wings']));
    finds('primary and secondary', _entry(secondary: const [Muscle.lats]));
    finds('no equipment', _entry(equipment: const []));
    finds('unknown equipment', _entry(equipment: const ['anvil']));
    finds('2 steps', _entry(steps: _steps.sublist(1)));
    finds('not a sentence', _entry(steps: [..._steps, 'and again']));
    finds('too long', _entry(steps: [..._steps, 'A${'a' * longestStep}.']));

    test('an id or a name that is there twice', () {
      expect(
        libraryMistakes([
          _entry(),
          _entry(name: 'Chin-Up'),
          _entry(id: '0653', name: 'pull-up'),
        ]),
        [contains('id is there twice'), contains('name pull-up')],
      );
    });
  });

  test('the library is sorted by id', () {
    final library = libraryOf([
      _entry(id: '2', name: 'B'),
      _entry(id: '1', name: 'A'),
    ]);
    expect([for (final entry in library.entries) entry.id], ['1', '2']);
  });

  test('the version follows the content', () {
    expect(libraryVersionOf('abc'), libraryVersionOf('abc'));
    expect(libraryVersionOf('abc'), isNot(libraryVersionOf('abd')));
    expect(libraryVersionOf('abc'), startsWith('1-'));
    expect(libraryVersionOf('abc', format: 2), startsWith('2-'));
  });

  test('an entry becomes a library exercise of the app', () {
    final exercise = _entry().toExercise();
    expect((exercise.id, exercise.libraryId), ('lib.0652', '0652'));
    expect(exercise.source, ExerciseSource.library);
    expect(exercise.isCustom, isFalse);
    expect(exercise.equipment, [Equipment.bodyweight, Equipment.pullUpBar]);
    expect(exercise.instructions, _steps);
  });
}
