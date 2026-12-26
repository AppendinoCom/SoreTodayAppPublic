import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/builtin/plan_texts.dart';
import 'package:soretoday/domain/cardio/cardio_catalogue.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/exercise_translation.dart';
import 'package:soretoday/domain/library/movement.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/settings/app_language.dart';
import 'package:soretoday/features/exercises/exercise_list_logic.dart';

const _bench = Exercise(
  id: 'lib.0025',
  name: 'Barbell Bench Press',
  primaryMuscles: ['Chest'],
  equipment: ['barbell'],
  source: ExerciseSource.library,
  libraryId: '0025',
  instructions: ['Lie down.', 'Press.'],
);

const _programs = Exercise(
  id: 'bench',
  name: 'Barbell Bench Press',
  libraryId: '0025',
);

const _own = Exercise(id: 'own.1', name: 'DB Curl', source: ExerciseSource.own);

void main() {
  final shown = translatedExercises(
    {_bench.id: _bench, _programs.id: _programs},
    {'0025': 'Жим лёжа'},
  );
  final bench = shown[_bench.id]!;

  test('only the exercises of the library take the translated name', () {
    expect(bench.name, 'Жим лёжа');
    expect(shown[_programs.id]!.name, 'Barbell Bench Press');
  });

  test('one a program brought is named by the texts of the plans', () {
    const texts = PlanTexts({'DB Curl': 'Подъём гантелей'});
    const curl = Exercise(id: 'db-curl', name: 'DB Curl');
    final shown = translatedExercises(
      {curl.id: curl, _own.id: _own},
      const {},
      texts,
    );
    expect(shown[curl.id]!.name, 'Подъём гантелей');
    expect(shown[curl.id]!.storedName, 'DB Curl');
    expect(shown[_own.id]!.name, 'DB Curl');
  });

  test('what is stored and what rules read stays English', () {
    expect(bench.toJson(), _bench.toJson());
    expect(bench.copyWith(videoUrl: () => 'x').storedName, _bench.name);
    expect(bench.copyWith(name: 'Mine').storedName, 'Mine');
    expect(movementOf(bench), movementOf(_bench));
  });

  test('a search finds it by both names, a list files it by the shown one', () {
    final index = ExerciseIndex([bench]);
    for (final query in ['жим', 'bench', 'bb bench']) {
      expect(index.find(ExerciseFilter(query: query)), [bench], reason: query);
    }
    expect(index.sections(const ExerciseFilter()).single.title, 'Ж');
  });

  test('steps are translated only while they are the library ones', () {
    List<String> steps(Exercise exercise) => shownStepsOf(
      exercise,
      english: _bench.instructions,
      translated: ['Ляг.', 'Жми.'],
    );
    expect(steps(bench), ['Ляг.', 'Жми.']);
    expect(steps(bench.copyWith(instructions: ['My step.'])), ['My step.']);
  });

  group('the bundled files', () {
    String read(String path) => File('assets/library/$path').readAsStringSync();
    final library = withCardioEntries(
      decodeExerciseLibrary(read('exercises.json')),
    );

    for (final language in AppLanguage.values) {
      if (language == AppLanguage.en) continue;
      test('name every exercise in ${language.code}', () {
        final names = decodeExerciseNames(read('names/${language.code}.json'));
        expect(names.keys.toSet(), library.byId.keys.toSet());
        expect(names.values.where((name) => name.trim().isEmpty), isEmpty);
      });
    }

    for (final file in Directory('assets/library/steps').listSync()) {
      final name = file.uri.pathSegments.last;
      test('have as many steps as English in $name', () {
        final steps = decodeExerciseSteps(read('steps/$name'));
        expect(
          jsonEncode([
            for (final entry in library.entries)
              if ((steps[entry.id] ?? const []).length != entry.steps.length)
                entry.id,
          ]),
          '[]',
        );
      });
    }
  });
}
