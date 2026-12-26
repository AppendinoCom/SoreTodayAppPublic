import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/plates/plates_calculator.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';

const _config = PlatesConfig();

PlateBreakdown _barbell(num target, {PlatesConfig config = _config}) =>
    calculatePlates(target, bar: BarKind.barbell, config: config);

void main() {
  group('plates per side', () {
    test('100 kg on a 20 kg bar is 25 + 15 a side', () {
      final result = _barbell(100);

      expect(result.perSide, const [PlateCount(25, 1), PlateCount(15, 1)]);
      expect(result.loadedKg, 100);
      expect(result.differenceKg, 0);
      expect(result.isExact, isTrue);
      expect(result.barKg, 20);
      expect(result.sides, 2);
    });

    test('several plates of one size are counted', () {
      final result = _barbell(182.5);

      expect(result.perSide, const [
        PlateCount(25, 3),
        PlateCount(5, 1),
        PlateCount(1.25, 1),
      ]);
      expect(result.isExact, isTrue);
    });

    test('the bar alone needs no plates', () {
      final result = _barbell(20);

      expect(result.perSide, isEmpty);
      expect(result.isBarOnly, isTrue);
      expect(result.isExact, isTrue);
      expect(result.belowKg, isNull);
      expect(result.aboveKg, 22.5);
    });

    test('a target between two loads gives the lower one and both '
        'neighbours', () {
      final result = _barbell(101);

      expect(result.loadedKg, 100);
      expect(result.differenceKg, -1);
      expect(result.isExact, isFalse);
      expect(result.belowKg, 100);
      expect(result.aboveKg, 102.5);
    });

    test('an exact target has the next loads on each side as neighbours', () {
      final result = _barbell(100);

      expect(result.belowKg, 97.5);
      expect(result.aboveKg, 102.5);
    });

    test('a target lighter than the bar loads the bar and is not exact '
        '(the old app called it achievable)', () {
      final result = _barbell(10);

      expect(result.perSide, isEmpty);
      expect(result.loadedKg, 20);
      expect(result.differenceKg, 10);
      expect(result.isExact, isFalse);
      expect(result.belowKg, isNull);
      expect(result.aboveKg, 20);
    });

    test('finds a load the old greedy calculator missed: 2 x 20 a side '
        'with only 25 and 20 kg plates', () {
      final result = _barbell(
        100,
        config: const PlatesConfig(plates: [25, 20]),
      );

      expect(result.perSide, const [PlateCount(20, 2)]);
      expect(result.isExact, isTrue);
    });

    test('uses the fewest plates, heavier sizes first', () {
      final result = _barbell(
        80,
        config: const PlatesConfig(plates: [10, 15, 20, 25]),
      );

      expect(result.perSide, const [PlateCount(20, 1), PlateCount(10, 1)]);
    });

    test('with coarse plates the neighbours are the real loads', () {
      final result = _barbell(75, config: const PlatesConfig(plates: [20, 15]));

      // A side can hold 0, 15, 20, 30, 35, 40... kg.
      expect(result.loadedKg, 60);
      expect(result.perSide, const [PlateCount(20, 1)]);
      expect(result.belowKg, 60);
      expect(result.aboveKg, 80);
    });

    test('no plates at all: only the bar can be loaded', () {
      final result = _barbell(60, config: const PlatesConfig(plates: []));

      expect(result.loadedKg, 20);
      expect(result.perSide, isEmpty);
      expect(result.belowKg, 20);
      expect(result.aboveKg, isNull);
    });

    test('plate sizes may come unsorted, repeated or zero', () {
      final result = _barbell(
        70,
        config: const PlatesConfig(plates: [5, 20, 0, 20, 5]),
      );

      expect(result.perSide, const [PlateCount(20, 1), PlateCount(5, 1)]);
    });
  });

  group('bar kinds', () {
    test('a dumbbell target is one dumbbell on its handle', () {
      final result = calculatePlates(
        22.5,
        bar: BarKind.dumbbell,
        config: _config,
      );

      expect(result.barKg, 2.5);
      expect(result.perSide, const [PlateCount(10, 1)]);
      expect(result.isExact, isTrue);
    });

    test('the other bar uses its own weight', () {
      final result = calculatePlates(
        35,
        bar: BarKind.otherBar,
        config: _config,
      );

      expect(result.barKg, 15);
      expect(result.perSide, const [PlateCount(10, 1)]);
    });

    test('bar weights follow the settings', () {
      const config = PlatesConfig(
        barWeight: 15,
        dumbbellHandleWeight: 2,
        otherBarWeight: 7.5,
      );

      expect(BarKind.barbell.weightIn(config), 15);
      expect(BarKind.dumbbell.weightIn(config), 2);
      expect(BarKind.otherBar.weightIn(config), 7.5);
      expect(BarKind.ezBar.weightIn(config), 10);
      expect(BarKind.smithMachine.weightIn(config), 20);
      expect(BarKind.trapBar.weightIn(config), 25);
      expect(BarKind.none.weightIn(config), 0);
    });

    test('without a bar the plates are one stack making the whole weight', () {
      final result = calculatePlates(32.5, bar: BarKind.none, config: _config);

      expect(result.barKg, 0);
      expect(result.sides, 1);
      expect(result.perSide, const [
        PlateCount(25, 1),
        PlateCount(5, 1),
        PlateCount(2.5, 1),
      ]);
      expect(result.belowKg, 31.25);
      expect(result.aboveKg, 33.75);
    });

    test('a bar of any weight can be given directly', () {
      final result = breakDownPlates(
        40,
        loading: PlateLoading(barWeight: 12, plates: const [10, 4]),
      );

      expect(result.perSide, const [PlateCount(10, 1), PlateCount(4, 1)]);
      expect(result.isExact, isTrue);
    });
  });

  group('pounds', () {
    test('the target is taken in pounds and stored in kilograms', () {
      final result = calculatePlates(
        135,
        bar: BarKind.barbell,
        config: _config,
        unit: WeightUnit.lb,
      );

      expect(result.targetKg, closeTo(61.235, 0.001));
      expect(result.loadedKg, 60);
      expect(result.perSide, const [PlateCount(20, 1)]);
      expect(result.shown(result.loadedKg), 132.3);
      expect(result.shown(result.barKg), 44.1);
      expect(result.shownDifference, -2.7);
      expect(result.shown(result.aboveKg!), 137.8);
    });

    test('pound plates stored in kilograms still add up to the pound '
        'target', () {
      const config = PlatesConfig(
        barWeight: 20.412,
        plates: [20.412, 11.34, 4.536, 2.268, 1.134],
      );
      final result = calculatePlates(
        225,
        bar: BarKind.barbell,
        config: config,
        unit: WeightUnit.lb,
      );

      expect(result.perSide, const [PlateCount(20.412, 2)]);
      expect(result.isExact, isTrue);
      expect(result.shown(result.loadedKg), 225);
    });
  });

  group('loadable weights', () {
    final loading = PlateLoading.of(BarKind.barbell, _config);

    test('nearest picks the closer load and the heavier of a tie', () {
      expect(loading.nearest(100.9), 100);
      expect(loading.nearest(101.3), 102.5);
      expect(loading.nearest(101.25), 102.5);
      expect(loading.nearest(100), 100);
    });

    test('nearest never goes under the bar', () {
      expect(loading.nearest(13.5), 20);
      expect(loading.nearest(0), 20);
    });

    test('below and above skip the weight itself', () {
      expect(loading.below(100), 97.5);
      expect(loading.above(100), 102.5);
      expect(loading.below(20), isNull);
    });

    test('a weight that cannot be loaded has no plates', () {
      expect(loading.platesFor(101), isEmpty);
    });

    test('a very heavy target stays answerable', () {
      final result = _barbell(5000);

      expect(result.loadedKg, lessThanOrEqualTo(5000));
      expect(result.perSide, isNotEmpty);
    });
  });

  group('detectBarKind', () {
    test('names the bar from the exercise name', () {
      expect(detectBarKind('Barbell Bench Press'), BarKind.barbell);
      expect(detectBarKind('DB Incline Press'), BarKind.dumbbell);
      expect(detectBarKind('Dumbbell Lateral Raise'), BarKind.dumbbell);
      expect(detectBarKind('Hammer Curl'), BarKind.dumbbell);
      expect(detectBarKind('EZ-Bar Curl'), BarKind.ezBar);
      expect(detectBarKind('Preacher Curl'), BarKind.ezBar);
      expect(detectBarKind('Trap Bar Deadlift'), BarKind.trapBar);
      expect(detectBarKind('Smith Squat'), BarKind.smithMachine);
    });

    test('hides the calculator for cables, machines and bodyweight', () {
      expect(detectBarKind('Cable Crunch'), isNull);
      expect(detectBarKind('Leg Press'), isNull);
      expect(detectBarKind('Lat Pulldown'), isNull);
      expect(detectBarKind('Pull-Up'), isNull);
      expect(detectBarKind('Machine Chest Press'), isNull);
    });

    test('an unknown exercise counts as a barbell exercise', () {
      expect(detectBarKind('Good Morning'), BarKind.barbell);
    });

    test('a Smith machine exercise gets the Smith bar (the old app hid '
        'the calculator for it)', () {
      expect(detectBarKind('Smith Machine Squat'), BarKind.smithMachine);
    });

    test('equipment tags count like the name', () {
      expect(
        detectBarKind('Incline Press', equipment: const ['dumbbell']),
        BarKind.dumbbell,
      );
      expect(detectBarKind('Fly', equipment: const ['cable']), isNull);
    });

    test('equipment tags are read with their hyphens', () {
      expect(
        detectBarKind('Deadlift', equipment: const ['trap-bar']),
        BarKind.trapBar,
      );
      expect(detectBarKind('Curl', equipment: const ['ez-bar']), BarKind.ezBar);
      expect(detectBarKind('Slam', equipment: const ['medicine-ball']), isNull);
      expect(detectBarKind('Rollout', equipment: const ['ab-wheel']), isNull);
    });

    test('an exercise whose tags name no bar gets none: a kettlebell '
        'swing is not loaded on a barbell', () {
      expect(detectBarKind('Swing', equipment: const ['kettlebell']), isNull);
      expect(detectBarKind('Sled drag', equipment: const ['other']), isNull);
      expect(detectBarKind('Carry', equipment: const ['added-weight']), isNull);
      expect(
        detectBarKind('Good Morning', equipment: const ['barbell']),
        BarKind.barbell,
      );
      expect(
        detectBarKind('Hip Thrust', equipment: const ['barbell', 'bench']),
        BarKind.barbell,
      );
    });

    test('"db" inside a word is not a dumbbell', () {
      expect(detectBarKind('Landmine Sandbag Row'), BarKind.barbell);
    });
  });
}
