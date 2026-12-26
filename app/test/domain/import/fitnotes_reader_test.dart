import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/import/foreign_history.dart';
import 'package:soretoday/domain/import/foreign_reader.dart';

import 'foreign_samples.dart';

void main() {
  ForeignHistory read(
    String text, {
    ForeignWeightUnit unit = ForeignWeightUnit.kg,
  }) => readForeignHistory(ForeignFormat.fitNotes, text, assumedUnit: unit);

  group('Android', () {
    test('one workout a day, without title or duration', () {
      final history = read(fitNotesAndroid);
      expect(history.workouts, hasLength(2));
      final first = history.workouts.first;
      expect(first.title, isNull);
      expect(first.endedAt, isNull);
      // A day without a time is put at noon.
      expect(first.startedAt, DateTime(2020, 12, 30, 12));
      expect(first.exercises.first.category, 'Chest');
    });

    test('each row in its own unit', () {
      final history = read(fitNotesAndroid, unit: ForeignWeightUnit.lb);
      expect(history.isUnitStated, isTrue);
      final bench = history.workouts.first.exercises.first.sets;
      expect(bench[0].weightKg, 100);
      expect(bench[1].weightKg, closeTo(102.058, 0.001));
      expect(bench[1].note, 'Felt heavy');
    });

    test('time and distance', () {
      final history = read(fitNotesAndroid);
      final treadmill = history.workouts.first.exercises.last.sets.single;
      expect(treadmill.meters, 3000);
      expect(treadmill.seconds, 1200);
      final plank = history.workouts.last.exercises.single.sets.single;
      expect(plank.seconds, 90);
    });

    test('a row without an exercise is skipped', () {
      expect(read(fitNotesAndroid).skippedRows, 1);
    });

    test('an older export names the unit in the weight column', () {
      final history = read(fitNotesAndroidOld);
      expect(history.weightUnit, ForeignWeightUnit.lb);
      final curl = history.workouts.single.exercises.single.sets.single;
      expect(curl.weightKg, closeTo(29.484, 0.001));
    });
  });

  test('iOS: kilograms first, kinds of set and notes', () {
    final history = read(fitNotesIos, unit: ForeignWeightUnit.lb);
    expect(history.weightUnit, ForeignWeightUnit.kg);
    final sets = history.workouts.single.exercises.single.sets;
    expect(
      [for (final s in sets) s.kind],
      [ForeignSetKind.warmup, ForeignSetKind.working, ForeignSetKind.drop],
    );
    expect([for (final s in sets) s.weightKg], [10, 20, 15]);
    expect(sets[1].note, 'Slow negatives');
  });

  test('a Strong file read as FitNotes names what is missing', () {
    expect(
      () => read(strongOld),
      throwsA(
        isA<ForeignFileException>()
            .having((e) => e.column, 'column', 'Exercise')
            .having((e) => e.looksLike, 'looks like', ForeignFormat.strong),
      ),
    );
  });
}
