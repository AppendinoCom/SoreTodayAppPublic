import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/export/csv_export.dart';
import 'package:soretoday/domain/import/csv_table.dart';
import 'package:soretoday/domain/import/foreign_history.dart';
import 'package:soretoday/domain/import/foreign_import.dart';
import 'package:soretoday/domain/import/foreign_names.dart';
import 'package:soretoday/domain/import/foreign_reader.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/exercise_matching.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/distance_unit.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';

import '../export/csv_samples.dart';

final _matcher = ForeignNameMatcher(
  LibraryMatcher(ExerciseLibrary(version: 't', entries: const [])),
);

final _existing = {
  for (final MapEntry(:key, :value) in csvNames.entries)
    key: Exercise(id: key, name: value, isCustom: true),
};

String _export({
  WeightUnit weightUnit = WeightUnit.kg,
  DistanceUnit distanceUnit = DistanceUnit.km,
}) => workoutsCsv(
  CsvExportInput(
    workouts: csvWorkouts,
    exerciseNames: csvNames,
    programs: {'prog': csvProgram},
    notes: csvNotes,
    weightUnit: weightUnit,
    distanceUnit: distanceUnit,
  ),
)!;

ForeignImport _import(String text) => convertForeignHistory(
  readForeignHistory(ForeignFormat.soreToday, text),
  matcher: _matcher,
  existing: _existing,
);

/// What a logged set holds, but when it was logged.
List<Object?> _fields(LoggedSet set, {required bool exactWeight}) => [
  set.type,
  set.index,
  exactWeight ? set.weight : set.weight?.toDouble().toStringAsFixed(1),
  set.weightText,
  set.reps,
  set.seconds,
  set.meters,
  set.rir,
  set.restSecondsActual,
  set.cardio,
];

void _expectSameSets(
  List<Workout> read,
  List<Workout> original, {
  bool exactWeight = true,
}) {
  expect(read, hasLength(original.length));
  for (final (index, workout) in read.indexed) {
    final source = original[index];
    expect(workout.startedAt, source.startedAt);
    expect(workout.completedAt, source.completedAt);
    expect(
      [for (final e in workout.exercises) e.exerciseId],
      [for (final e in source.exercises) e.exerciseId],
    );
    for (final (position, exercise) in workout.exercises.indexed) {
      expect(
        [
          for (final set in exercise.sets)
            _fields(set, exactWeight: exactWeight),
        ],
        [
          for (final set in source.exercises[position].sets)
            _fields(set, exactWeight: exactWeight),
        ],
      );
    }
  }
}

void main() {
  test('the export is recognised as this app\'s own', () {
    expect(
      detectForeignFormat(CsvTable.parse(_export())),
      ForeignFormat.soreToday,
    );
  });

  test('export, read back: the same workouts, exercises and sets', () {
    final imported = _import(_export());
    expect(imported.history.weightUnit, ForeignWeightUnit.kg);
    expect(imported.history.isUnitStated, isTrue);
    expect(imported.history.skippedRows, 0);
    expect(imported.createdCount, 0);
    // The empty workout has no row, so it does not come back.
    _expectSameSets(imported.workouts, csvWorkouts.take(2).toList());
    expect(imported.workouts.map((w) => w.name), ['Upper A', 'Cardio']);
  });

  test('pounds and miles come back to the gram and the centimetre', () {
    final imported = _import(
      _export(weightUnit: WeightUnit.lb, distanceUnit: DistanceUnit.mi),
    );
    expect(imported.history.weightUnit, ForeignWeightUnit.lb);
    _expectSameSets(
      imported.workouts,
      csvWorkouts.take(2).toList(),
      exactWeight: false,
    );
  });

  test('the note of an exercise comes back with its line break', () {
    final notes = _import(_export()).notes;
    expect(notes.single.exerciseId, 'own.bench');
    expect(notes.single.text, 'Elbows in, "slow" down\nnext time: 85');
  });

  test('reading the same file twice gives the same ids', () {
    expect(
      _import(_export()).workouts.map((w) => w.id),
      _import(_export()).workouts.map((w) => w.id),
    );
  });

  test('RPE alone is read as 10 − RPE reps in reserve', () {
    const text =
        'workout_id,start_time,exercise,set_type,weight,weight_unit,reps,rpe\n'
        'a,2026-03-07 18:20:05,Squat,working,100,kg,5,8.5\n'
        'a,2026-03-07 18:20:05,Squat,warm-up,60,kg,5,\n'
        'a,2026-03-07 18:20:05,Squat,nonsense,60,kg,5,\n';
    final imported = _import(text);
    final sets = imported.workouts.single.exercises.single.sets;
    expect(sets.map((s) => s.rir), [1.5, null]);
    expect(imported.history.skippedRows, 1);
  });

  test('a file without a needed column says which', () {
    expect(
      () => readForeignHistory(
        ForeignFormat.soreToday,
        'workout_id,start_time,exercise\na,2026-03-07,Squat\n',
      ),
      throwsA(
        isA<ForeignFileException>().having(
          (e) => e.column,
          'column',
          'set_type',
        ),
      ),
    );
  });
}
