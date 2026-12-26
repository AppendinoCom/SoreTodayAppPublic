import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_catalogue.dart';
import 'package:soretoday/domain/import/fitbod_names.dart';
import 'package:soretoday/domain/import/foreign_history.dart';
import 'package:soretoday/domain/import/foreign_import.dart';
import 'package:soretoday/domain/import/foreign_names.dart';
import 'package:soretoday/domain/import/foreign_reader.dart';
import 'package:soretoday/domain/import/stable_id.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/exercise_matching.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/workout.dart';

/// The cases the API is held to as well, so a file imported on the web and
/// in the app gives the same workouts under the same ids
/// (`api/src/engine/import/history-import.shared.test.ts`).
void main() {
  final shared = jsonDecode(
    File('../fixtures/history-import.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final matcher = ForeignNameMatcher(
    LibraryMatcher(
      withCardioEntries(
        decodeExerciseLibrary(
          File('assets/library/exercises.json').readAsStringSync(),
        ),
      ),
    ),
  );
  List<Map<String, Object?>> maps(String key) =>
      (shared[key]! as List<Object?>).cast<Map<String, Object?>>();

  test('stable ids', () {
    final ids = shared['stableIds']! as Map<String, Object?>;
    expect({for (final text in ids.keys) text: stableIdOf(text)}, ids);
  });

  test('names in the library', () {
    final names = shared['names']! as Map<String, Object?>;
    expect({
      for (final name in names.keys) name: matcher.match(name)?.exerciseId,
    }, names);
  });

  test('what Fitbod means by its names', () {
    final names = shared['fitbodNames']! as Map<String, Object?>;
    expect({
      for (final name in names.keys)
        name: matcher.match(name, ForeignFormat.fitbod)?.exerciseId,
    }, names);
  });

  test('every name of the Fitbod table is in the library', () {
    for (final MapEntry(key: name, value: entry) in fitbodNames.entries) {
      expect(matcher.match(name, ForeignFormat.fitbod)?.name, entry);
    }
  });

  for (final each in maps('cases')) {
    test(each['name']! as String, () {
      final read = readForeignHistory(
        ForeignFormat.values.byName(each['format']! as String),
        each['csv']! as String,
        assumedUnit: ForeignWeightUnit.values.byName(
          each['unit'] as String? ?? 'kg',
        ),
      );
      final import = convertForeignHistory(
        each['includeWalks'] == true ? read : read.withoutWalks(),
        matcher: matcher,
        existing: _existing(each['existing'] as List<Object?>?),
        picked: ((each['picked'] as Map<String, Object?>?) ?? const {})
            .cast<String, String>(),
      );
      final clock = import.format == ForeignFormat.fitbod ? _utc : _clock;
      expect(jsonDecode(jsonEncode(_written(import, clock))), each['expected']);
    });
  }

  for (final each in maps('refused')) {
    test('refused: ${each['name']}', () {
      final looksLike = each['looksLike'] as String?;
      expect(
        () => readForeignHistory(
          ForeignFormat.values.byName(each['format']! as String),
          each['csv']! as String,
        ),
        throwsA(
          isA<ForeignFileException>()
              .having((e) => e.problem.name, 'problem', each['problem'])
              .having((e) => e.column, 'column', each['column'])
              .having((e) => e.looksLike?.name, 'looks like', looksLike),
        ),
      );
    });
  }
}

Map<String, Exercise> _existing(List<Object?>? list) => {
  for (final each in (list ?? const []).cast<Map<String, Object?>>())
    each['id']! as String: Exercise(
      id: each['id']! as String,
      name: each['name']! as String,
      source: ExerciseSource.values.byName(each['source']! as String),
      isArchived: each['archived'] == true,
    ),
};

/// What an import brings, in the shape the cases keep it.
Map<String, Object?> _written(
  ForeignImport import,
  String Function(DateTime) clock,
) => {
  'unit': import.history.weightUnit.name,
  'isUnitStated': import.history.isUnitStated,
  'skippedRows': import.history.skippedRows,
  if (import.format == ForeignFormat.fitbod)
    'walks': import.history.walks.length,
  'names': {
    for (final MapEntry(key: name, value: it) in import.names.byName.entries)
      name: [it.exerciseId, it.origin.name, it.setCount],
  },
  'newExercises': [
    for (final exercise in import.names.newExercises)
      {
        'id': exercise.id,
        'name': exercise.name,
        'primaryMuscles': exercise.primaryMuscles,
        'equipment': exercise.equipment,
        'inputMode': exercise.inputMode?.name,
      },
  ],
  'workouts': [
    for (final workout in import.workouts)
      {
        'id': workout.id,
        'startedAt': clock(workout.startedAt),
        'completedAt': clock(workout.completedAt!),
        'name': workout.name,
        'plan': workout.plan!.toJson(),
        'exercises': [
          for (final exercise in workout.exercises)
            {
              'exercise': exercise.exerciseId,
              'slot': exercise.slotId,
              'sets': [for (final set in exercise.sets) _set(set)],
            },
        ],
      },
  ],
  'notes': [
    for (final note in import.notes)
      {
        'exercise': note.exerciseId,
        'text': note.text,
        'at': clock(note.createdAt),
      },
  ],
};

Map<String, Object?> _set(LoggedSet set) => {
  'type': set.type.name,
  'index': set.index,
  'weight': ?set.weight,
  'weightText': ?set.weightText,
  'reps': ?set.reps,
  'seconds': ?set.seconds,
  'meters': ?set.meters,
  'rir': ?set.rir,
  'restSeconds': ?set.restSecondsActual,
  'cardio': ?set.cardio?.toJson(),
};

/// The moment on the file's own clock.
String _clock(DateTime moment) =>
    moment.toLocal().toIso8601String().substring(0, 19);

/// The moment in UTC, which Fitbod's file is in.
String _utc(DateTime moment) =>
    moment.toUtc().toIso8601String().substring(0, 19);
