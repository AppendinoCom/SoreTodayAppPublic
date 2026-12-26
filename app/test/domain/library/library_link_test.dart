import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/exercise_matching.dart';
import 'package:soretoday/domain/library/library_link.dart';
import 'package:soretoday/domain/library/library_seed.dart';
import 'package:soretoday/domain/model/exercise.dart';

const _squatEntry = LibraryEntry(
  id: '0043',
  name: 'Barbell Full Squat',
  primaryMuscles: ['Quads'],
  secondaryMuscles: ['Glutes', 'Quads'],
  equipment: ['barbell'],
  steps: ['Squat down.', 'Stand up.'],
);

final _twin = _squatEntry.toExercise();

/// A program's exercise the name matching cannot pair.
const _program = Exercise(
  id: 'back-squat',
  name: 'Back Squat',
  videoUrl: 'https://youtu.be/abcdefghijk',
  note: 'Belt on.',
  substitutionIds: ['leg-press'],
);

void main() {
  test('a linked exercise takes what it lacks and keeps what is its own', () {
    final linked = linkToLibrary(_program, _twin);
    expect(linked.libraryId, '0043');
    expect(isLinkedToLibrary(linked), isTrue);
    expect(linked.primaryMuscles, ['Quads']);
    expect(linked.secondaryMuscles, ['Glutes']);
    expect(linked.equipment, ['barbell']);
    expect(linked.instructions, ['Squat down.', 'Stand up.']);
    expect((linked.id, linked.name), ('back-squat', 'Back Squat'));
    expect(linked.videoUrl, 'https://youtu.be/abcdefghijk');
    expect(linked.note, 'Belt on.');
    expect(linked.substitutionIds, ['leg-press']);
    expect(linked.source, ExerciseSource.program);
  });

  test('what the exercise has already is not overwritten', () {
    const own = Exercise(
      id: 'own.1',
      name: 'My squat',
      primaryMuscles: ['Glutes'],
      equipment: ['smith-machine'],
      isCustom: true,
    );
    final linked = linkToLibrary(own, _twin);
    expect(linked.primaryMuscles, ['Glutes']);
    expect(linked.equipment, ['smith-machine']);
    expect(linked.isCustom, isTrue);
  });

  test('unlinking takes the link and the library steps back, the rest '
      'stays', () {
    final unlinked = unlinkFromLibrary(
      linkToLibrary(_program, _twin),
      twin: _twin,
    );
    expect(isLinkedToLibrary(unlinked), isFalse);
    expect(canLinkToLibrary(unlinked), isTrue);
    expect(unlinked.instructions, isEmpty);
    expect(unlinked.primaryMuscles, ['Quads']);
    expect(unlinked.videoUrl, 'https://youtu.be/abcdefghijk');
    expect(unlinked.note, 'Belt on.');
  });

  test('an unlinked program exercise is not paired again by its name', () {
    const bench = Exercise(id: 'bench', name: 'Bench Press');
    final matcher = LibraryMatcher(
      ExerciseLibrary(
        version: 'v1',
        entries: const [
          LibraryEntry(id: '0025', name: 'Barbell Bench Press', steps: ['P.']),
        ],
      ),
    );
    final paired = librarySeed(const [bench], matcher, refresh: false).single;
    expect(paired.libraryId, '0025');
    final unlinked = unlinkFromLibrary(paired);
    expect(librarySeed([unlinked], matcher, refresh: false), isEmpty);
  });

  test('only exercises outside the library, not deleted, can be linked', () {
    expect(canLinkToLibrary(_program), isTrue);
    expect(canLinkToLibrary(_twin), isFalse);
    expect(canUnlinkFromLibrary(_twin), isFalse);
    const archived = Exercise(id: 'x', name: 'X', isArchived: true);
    expect(canLinkToLibrary(archived), isFalse);
    expect(canUnlinkFromLibrary(linkToLibrary(_program, _twin)), isTrue);
  });

  test('a chosen exercise stands for its library twin', () {
    final linked = linkToLibrary(_program, _twin);
    final catalogue = {_twin.id: _twin, linked.id: linked};
    expect(libraryTwinOf(_twin, catalogue)?.id, 'lib.0043');
    expect(libraryTwinOf(linked, catalogue)?.id, 'lib.0043');
    expect(libraryTwinOf(_program, catalogue), isNull);
  });
}
