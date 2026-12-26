import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/import/foreign_history.dart';
import 'package:soretoday/domain/import/foreign_reader.dart';

import 'foreign_samples.dart';

void main() {
  ForeignHistory read(
    String text, {
    ForeignWeightUnit unit = ForeignWeightUnit.kg,
  }) => readForeignHistory(ForeignFormat.strong, text, assumedUnit: unit);

  group('older export', () {
    test('groups by date and workout name and reads the duration', () {
      final history = read(strongOld, unit: ForeignWeightUnit.lb);
      expect(history.workouts, hasLength(2));
      final upper = history.workouts.first;
      expect(upper.title, 'Upper A');
      expect(upper.startedAt, DateTime(2023, 1, 15, 8, 30));
      expect(upper.endedAt, DateTime(2023, 1, 15, 9, 35));
      expect(upper.note, 'Gym was busy');
      expect(history.workouts.last.endedAt, DateTime(2023, 1, 17, 18, 45));
    });

    test('the same exercise twice in a workout is one with all sets', () {
      final upper = read(strongOld).workouts.first;
      expect(
        [for (final e in upper.exercises) e.name],
        ['Overhead Press (Barbell)', 'Pull Up'],
      );
      expect(upper.exercises.first.sets, hasLength(4));
    });

    test('reads W, D and F and a set note', () {
      final press = read(strongOld).workouts.first.exercises.first;
      expect(
        [for (final s in press.sets) s.kind],
        [
          ForeignSetKind.warmup,
          ForeignSetKind.working,
          ForeignSetKind.drop,
          ForeignSetKind.working,
        ],
      );
      expect(press.sets[1].rpe, 9);
      expect(press.sets[1].note, 'Grindy');
      final pullUp = read(strongOld).workouts.first.exercises.last;
      expect(pullUp.sets.last.toFailure, isTrue);
      expect(pullUp.sets.first.weightKg, isNull);
      expect(pullUp.sets.first.reps, 8);
    });

    test('weights are in the unit the lifter says, as the file has none', () {
      final inPounds = read(strongOld, unit: ForeignWeightUnit.lb);
      expect(inPounds.isUnitStated, isFalse);
      expect(inPounds.weightUnit, ForeignWeightUnit.lb);
      final deadlift = inPounds.workouts.last.exercises.single.sets.single;
      expect(deadlift.weightKg, closeTo(142.882, 0.001));
      final inKilos = read(strongOld);
      expect(inKilos.workouts.last.exercises.single.sets.single.weightKg, 315);
    });
  });

  group('newer export', () {
    test('reads semicolons, named units and seconds', () {
      final history = read(strongNew, unit: ForeignWeightUnit.lb);
      expect(history.isUnitStated, isTrue);
      expect(history.weightUnit, ForeignWeightUnit.kg);
      final workout = history.workouts.single;
      expect(workout.endedAt, DateTime(2024, 5, 2, 8));
      final bench = workout.exercises.first;
      expect(bench.sets.single.weightKg, 82.5);
      expect(bench.sets.single.rpe, 8);
      final rowing = workout.exercises.last.sets.single;
      expect(rowing.meters, 2000);
      expect(rowing.seconds, 480);
    });

    test('a note row is the exercise note, a rest timer row no set', () {
      final history = read(strongNew);
      final bench = history.workouts.single.exercises.first;
      expect(bench.note, 'Elbows in');
      expect(bench.sets, hasLength(1));
      expect(history.skippedRows, 1);
    });
  });

  test('a Hevy file read as Strong names what is missing', () {
    expect(
      () => read(hevyKg),
      throwsA(
        isA<ForeignFileException>()
            .having((e) => e.column, 'column', 'Date')
            .having((e) => e.looksLike, 'looks like', ForeignFormat.hevy),
      ),
    );
  });
}
