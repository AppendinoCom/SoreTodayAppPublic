import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/library_link.dart';
import 'package:soretoday/domain/model/exercise.dart';

typedef _Json = Map<String, Object?>;

List<String> _texts(_Json fields, String key) =>
    (fields[key]! as List<Object?>).cast<String>();

Exercise _exercise(_Json fields, {required ExerciseSource source}) => Exercise(
  id: source == ExerciseSource.library ? 'lib.0025' : 'own.1',
  name: 'Press',
  source: source,
  libraryId: fields['library_id'] as String?,
  primaryMuscles: _texts(fields, 'primary_muscles'),
  secondaryMuscles: _texts(fields, 'secondary_muscles'),
  equipment: _texts(fields, 'equipment'),
  instructions: _texts(fields, 'instructions'),
);

_Json _fields(Exercise exercise) => {
  'library_id': exercise.libraryId,
  'primary_muscles': exercise.primaryMuscles,
  'secondary_muscles': exercise.secondaryMuscles,
  'equipment': exercise.equipment,
  'instructions': exercise.instructions,
};

/// The cases the API reads too (`fixtures/library-link.json`).
void main() {
  final shared = jsonDecode(
    File('../fixtures/library-link.json').readAsStringSync(),
  ) as _Json;
  for (final entry in shared['cases']! as List<Object?>) {
    final each = entry! as _Json;
    test(each['name']! as String, () {
      final twin = _exercise(
        each['twin']! as _Json,
        source: ExerciseSource.library,
      );
      final paired = linkToLibrary(
        _exercise(each['exercise']! as _Json, source: ExerciseSource.own),
        twin,
      );
      expect(_fields(paired), each['paired']);
      expect(_fields(unlinkFromLibrary(paired, twin: twin)), each['unpaired']);
    });
  }
}
