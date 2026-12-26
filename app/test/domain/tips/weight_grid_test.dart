import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/plates/plates_calculator.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/epley.dart';
import 'package:soretoday/domain/tips/weight_grid.dart';

void main() {
  group('kilograms', () {
    const grid = WeightGrid(WeightUnit.kg);

    test('rounds to 2.5 kg, a tie going up', () {
      expect(grid.nearest(51), 50);
      expect(grid.nearest(51.3), 52.5);
      expect(grid.nearest(51.25), 52.5);
      expect(grid.nearest(50), 50);
      expect(grid.nearest(-3), 0);
    });

    test('the next weight over and under', () {
      expect(grid.above(50), 52.5);
      expect(grid.above(51), 52.5);
      expect(grid.below(50), 47.5);
      expect(grid.below(51), 50);
      expect(grid.below(2.5), 0);
      expect(grid.below(0), isNull);
    });

    test('one step is 2.5 kg', () => expect(grid.step, 2.5));
  });

  group('pounds', () {
    const grid = WeightGrid(WeightUnit.lb);
    double shown(double kg) => WeightUnit.lb.fromKg(kg);

    test('rounds to 5 lb in pounds, not to 5 of the stored kilograms '
        '(as the old app did)', () {
      final stored = WeightUnit.lb.toKg(137);

      expect(shown(grid.nearest(stored)), 135);
      expect(shown(grid.nearest(WeightUnit.lb.toKg(138))), 140);
    });

    test('a pound weight that went through kilograms stays on its step', () {
      final stored = WeightUnit.lb.toKg(135);

      expect(shown(grid.nearest(stored)), 135);
      expect(shown(grid.above(stored)), 140);
      expect(shown(grid.below(stored)!), 130);
    });

    test('one step is 5 lb', () {
      expect(grid.step, closeTo(2.268, 0.001));
    });
  });

  group('with a bar and plates', () {
    final grid = WeightGrid(
      WeightUnit.kg,
      loading: PlateLoading.of(
        BarKind.barbell,
        const PlatesConfig(plates: [20, 10, 5]),
      ),
    );

    test('rounds to what the plates can make', () {
      expect(grid.nearest(62.5), 60);
      expect(grid.nearest(66), 70);
      expect(grid.above(60), 70);
      expect(grid.below(60), 50);
    });

    test('nothing is lighter than the bar', () {
      expect(grid.nearest(12), 20);
      expect(grid.below(20), isNull);
    });

    test('without plates there is nothing heavier than the bar', () {
      final barOnly = WeightGrid(
        WeightUnit.kg,
        loading: PlateLoading(barWeight: 20, plates: const []),
      );

      expect(barOnly.above(20), 20);
      expect(barOnly.nearest(50), 20);
    });
  });

  group('Epley', () {
    test('one-rep max is weight x (1 + reps / 30)', () {
      expect(epleyOneRepMax(30, 12), closeTo(42, 1e-9));
      expect(epleyOneRepMax(11, 16), closeTo(16.867, 0.001));
    });

    test('the weight for a rep count comes back from the one-rep max', () {
      expect(epleyWeightFor(42, 10), closeTo(31.5, 1e-9));
    });

    test('projection: 30 kg x 12 is worth 31.5 kg x 10', () {
      expect(epleyProjection(30, 12, 10), closeTo(31.5, 1e-9));
      expect(epleyProjection(50, 10, 10), closeTo(50, 1e-9));
    });
  });
}
