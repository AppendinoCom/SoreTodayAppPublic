import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/exercise_matching.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/features/exercises/exercise_list_logic.dart';

/// The cases the web reads too (`web/src/catalog/exerciseIndex.test.ts`).
void main() {
  final shared = jsonDecode(
    File('../fixtures/exercise-search.json').readAsStringSync(),
  ) as Map<String, Object?>;
  List<String> strings(Object? list) =>
      ((list as List<Object?>?) ?? const []).cast<String>();
  List<Map<String, Object?>> maps(String key) =>
      (shared[key]! as List<Object?>).cast<Map<String, Object?>>();

  final exercises = [
    for (final each in maps('exercises'))
      Exercise(
        id: each['id']! as String,
        name: each['name']! as String,
        primaryMuscles: strings(each['muscles']),
        equipment: strings(each['equipment']),
        isCustom: each['source'] == 'own',
        source: each['source'] == 'library' ? ExerciseSource.library : null,
        libraryId: each['library_id'] as String?,
        isArchived: each['is_archived'] == true,
      ),
  ];

  for (final entry in shared['words']! as List<Object?>) {
    final [name as String, words] = entry! as List<Object?>;
    test('the words of $name', () {
      expect(nameWords(name).toList()..sort(), strings(words));
    });
  }

  for (final each in maps('cases')) {
    test(each['name']! as String, () {
      final asked = (each['filter'] as Map<String, Object?>?) ?? const {};
      final sections = exerciseSections(
        exercises,
        used: strings(each['used']).toSet(),
        grouping: ExerciseGrouping.values.byName(
          each['grouping'] as String? ?? 'alphabet',
        ),
        filter: ExerciseFilter(
          query: asked['query'] as String? ?? '',
          muscles: strings(asked['muscles']).toSet(),
          equipment: strings(asked['equipment']).toSet(),
          scope: ExerciseScope.values.byName(
            asked['scope'] as String? ?? 'all',
          ),
        ),
      );
      List<String> ids(List<String> ids) =>
          asked.containsKey('query') ? (ids.toList()..sort()) : ids;
      expect(
        [
          for (final section in sections)
            [
              section.title,
              ids([for (final exercise in section.exercises) exercise.id]),
            ],
        ],
        [
          for (final group in each['groups']! as List<Object?>)
            if (group case [final String title, final List<Object?> found])
              [title, ids(strings(found))],
        ],
      );
    });
  }
}
