import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/features/exercises/exercise_list_logic.dart';

void main() {
  const exercises = [
    Exercise(id: 'press', name: 'Bench Press', primaryMuscles: ['Chest']),
    Exercise(id: 'dip', name: 'Dip', primaryMuscles: ['Chest', 'Triceps']),
    Exercise(id: 'squat', name: 'Back Squat', primaryMuscles: ['Quads']),
    Exercise(id: 'drep', name: 'Drep s činkou', primaryMuscles: ['Quads']),
    Exercise(id: 'walk', name: '21s walk'),
    Exercise(id: 'gone', name: 'Abandoned', isArchived: true),
  ];

  List<String> names(List<ExerciseSection> sections) => [
    for (final section in sections)
      '${section.title}: ${section.exercises.map((e) => e.name).join(', ')}',
  ];

  test('by alphabet, digits last, deleted ones never', () {
    expect(names(exerciseSections(exercises)), [
      'B: Back Squat, Bench Press',
      'D: Dip, Drep s činkou',
      '#: 21s walk',
    ]);
  });

  test('by muscle, head to toe, those without a muscle last', () {
    expect(
      names(
        exerciseSections(const [
          ...exercises,
          Exercise(id: 'row', name: 'Row', primaryMuscles: ['lats']),
          Exercise(id: 'odd', name: 'Odd', primaryMuscles: ['Weak Point']),
        ], grouping: ExerciseGrouping.muscle),
      ),
      [
        'Chest: Bench Press, Dip',
        'Lats: Row',
        'Quads: Back Squat, Drep s činkou',
        'Weak Point: Odd',
        ': 21s walk',
      ],
    );
  });

  test('a muscle filter also finds a second muscle group', () {
    final sections = exerciseSections(
      exercises,
      filter: const ExerciseFilter(muscles: {'Triceps'}),
      grouping: ExerciseGrouping.muscle,
    );
    expect(names(sections), ['Triceps: Dip']);
  });

  test('several muscles find any of them, each under the one it matched', () {
    final sections = exerciseSections(
      exercises,
      filter: const ExerciseFilter(muscles: {'Triceps', 'Quads'}),
      grouping: ExerciseGrouping.muscle,
    );
    expect(names(sections), [
      'Triceps: Dip',
      'Quads: Back Squat, Drep s činkou',
    ]);
    expect(
      names(
        exerciseSections(
          exercises,
          filter: const ExerciseFilter(muscles: {'Triceps', 'Chest'}),
          grouping: ExerciseGrouping.muscle,
        ),
      ),
      ['Chest: Bench Press, Dip'],
      reason: 'an exercise of both shows once, under the first head to toe',
    );
  });

  group('the index', () {
    const library = [
      Exercise(
        id: 'lib.1',
        name: 'Barbell Bench Press',
        primaryMuscles: ['Chest'],
        equipment: ['barbell'],
        source: ExerciseSource.library,
        libraryId: '1',
      ),
      Exercise(
        id: 'lib.2',
        name: 'Dumbbell Biceps Curl',
        primaryMuscles: ['Biceps'],
        equipment: ['dumbbell'],
        source: ExerciseSource.library,
        libraryId: '2',
      ),
      Exercise(
        id: 'lib.3',
        name: 'Pull-Up',
        primaryMuscles: ['Lats'],
        equipment: ['bodyweight', 'pull-up-bar'],
        source: ExerciseSource.library,
        libraryId: '3',
      ),
      Exercise(
        id: 'lib.4',
        name: 'Incline Dumbbell Press',
        primaryMuscles: ['Chest'],
        equipment: ['dumbbell'],
        source: ExerciseSource.library,
        libraryId: '4',
      ),
      // A program's bench press, matched to the library's.
      Exercise(
        id: 'bench',
        name: 'Bench Press',
        primaryMuscles: ['Chest'],
        equipment: ['barbell'],
        libraryId: '1',
      ),
      Exercise(id: 'own.1', name: 'Zercher Carry', isCustom: true),
      Exercise(id: 'gone', name: 'Abandoned', isArchived: true),
    ];
    final index = ExerciseIndex(library, used: {'bench', 'lib.3'});
    List<String> ids(ExerciseFilter filter) => [
      for (final exercise in index.find(filter)) exercise.id,
    ];

    test('holds each exercise once, by name, without deleted ones', () {
      expect(ids(const ExerciseFilter()), [
        'bench',
        'lib.2',
        'lib.4',
        'lib.3',
        'own.1',
      ]);
      expect(index.length, 5);
    });

    test('search ignores case, accents and word order', () {
      final names = ExerciseIndex(exercises);
      List<String> found(String query) => [
        for (final exercise in names.find(ExerciseFilter(query: query)))
          exercise.id,
      ];
      expect(found('cinkou DREP'), ['drep']);
      expect(found('  b  '), ['squat', 'press']);
      expect(found('zzz'), isEmpty);
      expect(foldText('Ťažký  ŽĽAB, řeka'), 'tazky zlab, reka');
    });

    test('search knows short names and other spellings', () {
      expect(ids(const ExerciseFilter(query: 'db')), ['lib.2', 'lib.4']);
      expect(ids(const ExerciseFilter(query: 'bicep curls')), ['lib.2']);
      expect(ids(const ExerciseFilter(query: 'pullups')), ['lib.3']);
      expect(ids(const ExerciseFilter(query: 'pull up')), ['lib.3']);
    });

    test('a name that starts with the search comes first', () {
      expect(ids(const ExerciseFilter(query: 'press')), ['bench', 'lib.4']);
      expect(ids(const ExerciseFilter(query: 'inc')), ['lib.4']);
      expect(ids(const ExerciseFilter(query: 'dumbbell')), ['lib.2', 'lib.4']);
      // Starts with it, has a word that does, only holds it.
      expect(ids(const ExerciseFilter(query: 'p')), [
        'lib.3',
        'bench',
        'lib.4',
        'lib.2',
      ]);
    });

    test('search results are one section', () {
      final sections = index.sections(const ExerciseFilter(query: 'press'));
      expect(names(sections), [': Bench Press, Incline Dumbbell Press']);
      expect(index.sections(const ExerciseFilter(query: 'zzz')), isEmpty);
    });

    test('filters by where an exercise comes from', () {
      ExerciseFilter of(ExerciseScope scope) => ExerciseFilter(scope: scope);
      expect(ids(of(ExerciseScope.used)), ['bench', 'lib.3']);
      expect(ids(of(ExerciseScope.mine)), ['own.1']);
      expect(ids(of(ExerciseScope.library)), [
        'bench',
        'lib.2',
        'lib.4',
        'lib.3',
      ]);
    });

    test('filters by equipment, any of what is asked for', () {
      expect(ids(const ExerciseFilter(equipment: {'dumbbell'})), [
        'lib.2',
        'lib.4',
      ]);
      expect(ids(const ExerciseFilter(equipment: {'pull-up-bar'})), ['lib.3']);
      expect(ids(const ExerciseFilter(equipment: {'barbell', 'bodyweight'})), [
        'bench',
        'lib.3',
      ]);
    });

    test('a whole part of the body finds each of its muscles', () {
      expect(ids(const ExerciseFilter(muscles: {'Back'})), ['lib.3']);
      expect(ids(const ExerciseFilter(muscles: {'Lats'})), ['lib.3']);
      expect(ids(const ExerciseFilter(muscles: {'Traps'})), isEmpty);
      expect(ids(const ExerciseFilter(muscles: {'Traps', 'Lats'})), ['lib.3']);
    });

    test('filters work together and are counted without a list', () {
      const filter = ExerciseFilter(
        query: 'press',
        muscles: {'Chest'},
        equipment: {'dumbbell'},
        scope: ExerciseScope.library,
      );
      expect(ids(filter), ['lib.4']);
      expect(index.count(filter), 1);
      expect(index.count(const ExerciseFilter()), 5);
    });

    test('knows the muscle groups it holds, head to toe', () {
      expect(index.muscles, ['Chest', 'Lats', 'Biceps']);
    });

    test('the exercises trained last lead the picker', () {
      final recent = index.recent({
        'bench': DateTime(2026, 12, 1),
        'lib.3': DateTime(2026, 12, 4),
        'gone': DateTime(2026, 12, 5),
      });
      expect([for (final exercise in recent) exercise.id], ['lib.3', 'bench']);
      expect(index.recent({'bench': DateTime(2026)}, limit: 0), isEmpty);
    });

    test('a library exercise trained next to its twin is kept', () {
      final both = ExerciseIndex(library, used: {'bench', 'lib.1'});
      expect(
        [for (final e in both.find(const ExerciseFilter(query: 'bench'))) e.id],
        ['bench', 'lib.1'],
      );
    });
  });

  test('a filter knows whether it narrows anything', () {
    expect(const ExerciseFilter().isActive, isFalse);
    expect(const ExerciseFilter(query: ' ').isActive, isFalse);
    expect(const ExerciseFilter(scope: ExerciseScope.used).isActive, isTrue);
    expect(const ExerciseFilter(equipment: {'cable'}).isActive, isTrue);
    final cleared = const ExerciseFilter(muscles: {'Chest'})
        .copyWith(muscles: const {});
    expect(cleared.muscles, isEmpty);
    expect(cleared.isActive, isFalse);
  });
}
