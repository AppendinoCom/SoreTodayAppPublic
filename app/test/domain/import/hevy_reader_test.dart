import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/import/foreign_history.dart';
import 'package:soretoday/domain/import/foreign_reader.dart';

import 'foreign_samples.dart';

void main() {
  ForeignHistory read(String text) =>
      readForeignHistory(ForeignFormat.hevy, text);

  test('groups sets into workouts with title, start, end and note', () {
    final history = read(hevyKg);
    expect(history.workouts, hasLength(2));
    final push = history.workouts.first;
    expect(push.title, 'Push Day');
    expect(push.startedAt, DateTime(2024, 3, 7, 18, 20));
    expect(push.endedAt, DateTime(2024, 3, 7, 19, 35));
    expect(push.note, 'Felt strong');
    expect(
      [for (final e in push.exercises) e.name],
      ['Bench Press (Barbell)', 'Plank', 'Zercher Hold, Heavy'],
    );
    expect(history.weightUnit, ForeignWeightUnit.kg);
    expect(history.isUnitStated, isTrue);
  });

  test('reads warm-ups, drop sets, failure and RPE', () {
    final bench = read(hevyKg).workouts.first.exercises.first;
    expect(bench.note, 'Pause on chest');
    expect(
      [for (final s in bench.sets) s.kind],
      [
        ForeignSetKind.warmup,
        ForeignSetKind.working,
        ForeignSetKind.working,
        ForeignSetKind.drop,
      ],
    );
    // A warm-up has no effort even when the file rates it.
    expect(bench.sets[0].rpe, isNull);
    expect(bench.sets[1].rpe, 8.5);
    expect(bench.sets[2].toFailure, isTrue);
    expect(bench.sets[2].rpe, isNull);
    expect(bench.sets[3].weightKg, 80);
    expect(bench.sets[3].reps, 8);
  });

  test('reads time and distance', () {
    final history = read(hevyKg);
    final plank = history.workouts.first.exercises[1].sets.single;
    expect(plank.seconds, 60);
    expect(plank.reps, isNull);
    final run = history.workouts.last.exercises.single.sets.single;
    expect(run.meters, 5200);
    expect(run.seconds, 1800);
  });

  test('converts pounds to kilograms', () {
    final history = read(hevyLb);
    expect(history.weightUnit, ForeignWeightUnit.lb);
    final squat = history.workouts.single.exercises.single;
    expect(squat.sets, hasLength(2));
    expect(squat.sets.first.weightKg, closeTo(102.058, 0.001));
    expect(history.workouts.single.startedAt, DateTime(2024, 3, 8, 17));
  });

  test('names the missing column and the format the file looks like', () {
    expect(
      () => read(strongOld),
      throwsA(
        isA<ForeignFileException>()
            .having(
              (e) => e.problem,
              'problem',
              ForeignFileProblem.missingColumn,
            )
            .having((e) => e.column, 'column', 'start_time')
            .having((e) => e.looksLike, 'looks like', ForeignFormat.strong),
      ),
    );
  });

  test('an empty file or one without a single set is said to be so', () {
    expect(
      () => read(''),
      throwsA(
        isA<ForeignFileException>().having(
          (e) => e.problem,
          'problem',
          ForeignFileProblem.empty,
        ),
      ),
    );
    final header = hevyKg.trim().split('\n').first;
    expect(
      () => read('$header\n"A","x",,,"Bench",,,0,"normal",,,,,'),
      throwsA(
        isA<ForeignFileException>().having(
          (e) => e.problem,
          'problem',
          ForeignFileProblem.noSets,
        ),
      ),
    );
  });

  test('a row without a date or exercise is skipped and counted', () {
    final header = hevyKg.trim().split('\n').first;
    final history = read(
      '$header\n'
      '"A","7 Mar 2024, 18:20",,,"Bench",,,0,"normal",50,5,,,\n'
      '"A","not a date",,,"Bench",,,1,"normal",50,5,,,\n'
      '"A","7 Mar 2024, 18:20",,,"",,,2,"normal",50,5,,,',
    );
    expect(history.workouts.single.setCount, 1);
    expect(history.skippedRows, 2);
  });
}
