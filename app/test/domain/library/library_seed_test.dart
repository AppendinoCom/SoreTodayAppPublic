import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/equipment.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/exercise_matching.dart';
import 'package:soretoday/domain/library/library_seed.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';

const _bench = LibraryEntry(
  id: '0025',
  name: 'Barbell Bench Press',
  primaryMuscles: [Muscle.chest],
  secondaryMuscles: [Muscle.triceps, Muscle.shoulders],
  equipment: [Equipment.barbell],
  steps: ['Lie down.', 'Press.'],
);
const _curl = LibraryEntry(
  id: '0294',
  name: 'Dumbbell Biceps Curl',
  primaryMuscles: [Muscle.biceps],
  equipment: [Equipment.dumbbell],
  steps: ['Curl.'],
);

LibraryMatcher _library([List<LibraryEntry> entries = const [_bench, _curl]]) =>
    LibraryMatcher(ExerciseLibrary(version: 'v1', entries: entries));

/// [known] after the seed's changes are written.
Map<String, Exercise> _apply(
  Iterable<Exercise> known,
  List<Exercise> changed,
) => {
  for (final exercise in known) exercise.id: exercise,
  for (final exercise in changed) exercise.id: exercise,
};

void main() {
  test('a new library is added whole', () {
    final changed = librarySeed(const [], _library(), refresh: true);
    expect([for (final e in changed) e.id], ['lib.0025', 'lib.0294']);
    final bench = changed.first;
    expect(bench.source, ExerciseSource.library);
    expect(bench.libraryId, '0025');
    expect(bench.instructions, ['Lie down.', 'Press.']);
  });

  test('asking again after writing gives nothing', () {
    const program = Exercise(id: 'bench-press', name: 'Bench Press');
    final first = librarySeed(const [program], _library(), refresh: true);
    final known = _apply(const [program], first).values;
    expect(librarySeed(known, _library(), refresh: true), isEmpty);
    expect(librarySeed(known, _library(), refresh: false), isEmpty);
  });

  test('a program’s exercise takes what it lacks and stays itself', () {
    const program = Exercise(
      id: 'db-bicep-curl',
      name: 'DB Bicep Curl',
      videoUrl: 'https://youtu.be/abcdefghijk',
      note: 'Slow on the way down.',
      substitutionIds: ['hammer-curl'],
    );
    final changed = librarySeed(const [program], _library(), refresh: false);
    final curl = changed.single;
    expect((curl.id, curl.name), ('db-bicep-curl', 'DB Bicep Curl'));
    expect(curl.source, ExerciseSource.program);
    expect(curl.libraryId, '0294');
    expect(curl.primaryMuscles, [Muscle.biceps]);
    expect(curl.equipment, [Equipment.dumbbell]);
    expect(curl.instructions, ['Curl.']);
    expect(curl.videoUrl, 'https://youtu.be/abcdefghijk');
    expect(curl.note, 'Slow on the way down.');
    expect(curl.substitutionIds, ['hammer-curl']);
  });

  test('what a program says about its exercise is not overwritten', () {
    const program = Exercise(
      id: 'bench-press',
      name: 'Bench Press',
      primaryMuscles: [Muscle.chest, Muscle.triceps],
      equipment: [Equipment.smithMachine],
    );
    final bench = librarySeed(
      const [program],
      _library(),
      refresh: false,
    ).single;
    expect(bench.primaryMuscles, [Muscle.chest, Muscle.triceps]);
    // The library's secondary muscles, without what is primary here.
    expect(bench.secondaryMuscles, [Muscle.shoulders]);
    expect(bench.equipment, [Equipment.smithMachine]);
  });

  test('an exercise the library does not have is left alone', () {
    const program = Exercise(id: 'bayesian', name: 'Bayesian Cable Curl');
    expect(librarySeed(const [program], _library(), refresh: false), isEmpty);
  });

  test('the lifter’s own exercises are never touched', () {
    const own = Exercise(
      id: 'own.1',
      name: 'Barbell Bench Press',
      isCustom: true,
    );
    final changed = librarySeed(const [own], _library(), refresh: true);
    expect([for (final e in changed) e.id], ['lib.0025', 'lib.0294']);
  });

  test('a new version updates library exercises, not what the lifter set', () {
    final mine = _bench.toExercise().copyWith(
      videoUrl: () => 'https://youtu.be/abcdefghijk',
    );
    final newer = _library(const [
      LibraryEntry(
        id: '0025',
        name: 'Barbell Bench Press',
        primaryMuscles: [Muscle.chest],
        equipment: [Equipment.barbell, Equipment.bench],
        steps: ['Lie down.', 'Unrack.', 'Press.'],
      ),
      _curl,
    ]);
    final changed = librarySeed(
      [mine, _curl.toExercise()],
      newer,
      refresh: true,
    );
    final bench = changed.single;
    expect(bench.id, 'lib.0025');
    expect(bench.equipment, [Equipment.barbell, Equipment.bench]);
    expect(bench.instructions, hasLength(3));
    expect(bench.videoUrl, 'https://youtu.be/abcdefghijk');
  });

  test('a new version brings new steps to a program’s matched exercise', () {
    const program = Exercise(
      id: 'bench-press',
      name: 'Bench Press',
      libraryId: '0025',
      primaryMuscles: [Muscle.chest],
      equipment: [Equipment.barbell],
      instructions: ['Old step.'],
    );
    final bench = librarySeed(
      [program, _bench.toExercise(), _curl.toExercise()],
      _library(),
      refresh: true,
    ).single;
    expect(bench.id, 'bench-press');
    expect(bench.instructions, ['Lie down.', 'Press.']);
  });

  group('a pairing that was a mistake', () {
    const program = Exercise(
      id: 'curl',
      name: 'Curl',
      libraryId: '0025',
      primaryMuscles: [Muscle.biceps],
      equipment: [Equipment.dumbbell],
      instructions: ['Lie down.', 'Press.'],
    );
    bool wasBench(Exercise exercise) => exercise.libraryId == '0025';

    test('is made anew by the name', () {
      final changed = librarySeed(
        const [program],
        _library(),
        refresh: false,
        matchName: (_) => _curl,
        isMispaired: wasBench,
      );
      expect(changed.single.libraryId, '0294');
      expect(changed.single.instructions, _curl.steps);
      expect(
        librarySeed(
          changed,
          _library(),
          refresh: false,
          matchName: (_) => _curl,
          isMispaired: wasBench,
        ),
        isEmpty,
      );
    });

    test('goes with its steps where no library exercise is it', () {
      final changed = librarySeed(
        const [program],
        _library(),
        refresh: false,
        matchName: (_) => null,
        isMispaired: wasBench,
      );
      expect(changed.single.libraryId, isNull);
      expect(changed.single.instructions, isEmpty);
      expect(changed.single.primaryMuscles, [Muscle.biceps]);
    });

    test('the lifter’s own exercise keeps the pairing they chose', () {
      final changed = librarySeed(
        const [
          Exercise(id: 'curl', name: 'Curl', libraryId: '0025', isCustom: true),
        ],
        _library(),
        refresh: false,
        isMispaired: wasBench,
      );
      expect(changed, isEmpty);
    });
  });

  group('browsing', () {
    final exercises = [
      _bench.toExercise(),
      _curl.toExercise(),
      const Exercise(id: 'bench-press', name: 'Bench Press', libraryId: '0025'),
      const Exercise(id: 'gone', name: 'Gone', isArchived: true),
    ];

    test('an exercise a program brought hides its twin of the library', () {
      expect(
        [for (final e in browsableExercises(exercises)) e.id],
        ['lib.0294', 'bench-press'],
      );
    });

    test('a library exercise the lifter trained stays next to it', () {
      expect(
        [
          for (final e in browsableExercises(exercises, used: {'lib.0025'}))
            e.id,
        ],
        ['lib.0025', 'lib.0294', 'bench-press'],
      );
    });

    test('a deleted twin hides nothing', () {
      final all = [
        _bench.toExercise(),
        const Exercise(
          id: 'bench-press',
          name: 'Bench Press',
          libraryId: '0025',
          isArchived: true,
        ),
      ];
      expect([for (final e in browsableExercises(all)) e.id], ['lib.0025']);
    });
  });

  test('a backup carries only the library exercises the lifter changed', () {
    final plain = _bench.toExercise();
    expect(isChangedLibraryExercise(plain), isFalse);
    expect(
      isChangedLibraryExercise(plain.copyWith(videoUrl: () => 'https://v')),
      isTrue,
    );
    expect(
      isChangedLibraryExercise(
        const Exercise(id: 'p', name: 'P', videoUrl: 'https://v'),
      ),
      isFalse,
    );
  });

  test('an exercise keeps where it comes from through JSON', () {
    final library = Exercise.fromJson(_bench.toExercise().toJson());
    expect(library.source, ExerciseSource.library);
    expect(library.libraryId, '0025');
    expect(library.instructions, _bench.steps);

    final own = Exercise.fromJson(
      const Exercise(id: 'own.1', name: 'Mine', isCustom: true).toJson(),
    );
    expect((own.source, own.isCustom), (ExerciseSource.own, true));

    // A file written before exercises said where they come from.
    final old = Exercise.fromJson(const {'id': 'x', 'name': 'X'});
    expect((old.source, old.libraryId), (ExerciseSource.program, null));
    expect(old.instructions, isEmpty);
  });
}
