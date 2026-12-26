import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/gym_loads.dart';
import 'package:soretoday/domain/plates/bar_kind.dart';
import 'package:soretoday/domain/plates/plate_loading.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/tips/weight_grid.dart';
import 'package:soretoday/domain/watch/watch_weights.dart';

/// The watch's weight wheel walks the grid the phone's tips round to.
void main() {
  final bar = PlateLoading.of(BarKind.barbell, const PlatesConfig());

  test('on a bar with whole kilos picked, the wheel walks whole kilos', () {
    final grid = WeightGrid(
      WeightUnit.kg,
      loading: bar,
      choice: SuggestedWeightStep.whole,
    );
    final weights = wheelWeights(grid, [30]);
    expect(weights, containsAll([29.0, 30.0, 31.0, 32.0]));
    expect(weights, isNot(contains(32.5)));
    for (final w in weights) {
      expect(grid.nearest(w), w, reason: '$w is a weight the tips may name');
    }
  });

  test('on a bar the plates the gym lists decide the wheel', () {
    final grid = WeightGrid(
      WeightUnit.kg,
      loading: bar,
      steps: PlateSteps(bar),
      choice: SuggestedWeightStep.whole,
    );
    final weights = wheelWeights(grid, [37.5, 62.5]);
    expect(weights, containsAll([35.0, 37.5, 40.0, 60.0, 62.5]));
    expect(weights, isNot(contains(38.0)));
  });

  test('the gym’s kettlebells, not made-up weights', () {
    final grid = WeightGrid(
      WeightUnit.kg,
      steps: ListedWeights([8, 12, 16, 20, 24]),
    );
    expect(wheelWeights(grid, [16]), [8, 12, 16, 20, 24]);
  });

  test('a starting weight off the grid is offered as it is', () {
    const grid = WeightGrid(WeightUnit.kg);
    final weights = wheelWeights(grid, [61]);
    expect(weights, contains(61.0));
    expect(weights, containsAll([57.5, 60.0, 62.5]));
  });

  test('pounds go in whole pound steps, sent as kilograms', () {
    const grid = WeightGrid(WeightUnit.lb);
    final shown = [
      for (final w in wheelWeights(grid, [WeightUnit.lb.toKg(135)]))
        (WeightUnit.lb.fromKg(w) * 10).round() / 10,
    ];
    expect(shown, containsAll([125.0, 130.0, 135.0, 140.0, 145.0]));
    expect(shown, isNot(contains(132.5)));
  });

  test('the list reaches a dozen weights past the lightest and heaviest', () {
    const grid = WeightGrid(WeightUnit.kg);
    final weights = wheelWeights(grid, [40, 60]);
    expect(weights.first, 10);
    expect(weights.last, 90);
    expect(weights.length, 33);
  });

  test('never longer than the most a wheel holds', () {
    const grid = WeightGrid(WeightUnit.kg, choice: SuggestedWeightStep.fine);
    final weights = wheelWeights(grid, [20, 200]);
    expect(weights.length, lessThanOrEqualTo(wheelMost));
    expect(weights, containsAll([20.0, 200.0]));
  });

  test('a bodyweight exercise starts at no added weight, or has no wheel', () {
    const grid = WeightGrid(WeightUnit.kg);
    expect(wheelWeights(grid, [], withZero: true), isEmpty);
    final weighted = wheelWeights(grid, [10], withZero: true);
    expect(weighted.first, 0);
    expect(weighted, contains(10.0));
  });
}
