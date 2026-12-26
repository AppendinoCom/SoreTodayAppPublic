import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/gym_loads.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/plates/bar_kind.dart';
import 'package:soretoday/domain/plates/plate_loading.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';

import 'tips_support.dart';

WeightGrid _kg(SuggestedWeightStep choice, {WeightSteps? steps}) =>
    WeightGrid(WeightUnit.kg, steps: steps, choice: choice);

void main() {
  group('each step in kilograms', () {
    test('whole kilos: 18 kg, never 17.5', () {
      final grid = _kg(SuggestedWeightStep.whole);

      expect(grid.nearest(18), 18);
      expect(grid.nearest(17.4), 17);
      expect(grid.nearest(17.6), 18);
      expect(grid.nearest(30 * 0.6), 18);
    });

    test('half kilos', () {
      final grid = _kg(SuggestedWeightStep.fine);

      expect(grid.nearest(17.7), 17.5);
      expect(grid.nearest(17.8), 18);
      expect(grid.nearest(0.1 * 3 + 17), 17.5);
    });

    test('2.5 kg on dumbbell handles: the step wins over their plates', () {
      final grid = WeightGrid(
        WeightUnit.kg,
        loading: PlateLoading.of(BarKind.dumbbell, const PlatesConfig()),
        choice: SuggestedWeightStep.coarse,
      );

      expect(grid.nearest(18), 17.5);
      expect(grid.nearest(61), 60);
    });

    test('automatic keeps the rounding of before', () {
      final grid = _kg(SuggestedWeightStep.usual);

      expect(grid.nearest(18), 17.5);
      expect(grid.above(30), 32.5);
    });
  });

  test('a tie goes to the heavier weight', () {
    expect(_kg(SuggestedWeightStep.whole).nearest(17.5), 18);
    expect(_kg(SuggestedWeightStep.fine).nearest(17.25), 17.5);
    expect(_kg(SuggestedWeightStep.coarse).nearest(18.75), 20);
  });

  group('pounds', () {
    double shown(double kg) => WeightUnit.lb.fromKg(kg);
    const grid = WeightGrid(WeightUnit.lb, choice: SuggestedWeightStep.whole);

    test('steps of 2.5 lb, in pounds', () {
      expect(shown(grid.nearest(WeightUnit.lb.toKg(137))), 137.5);
      expect(shown(grid.above(WeightUnit.lb.toKg(137.5))), 140);
      expect(shown(grid.below(WeightUnit.lb.toKg(137.5))!), 135);
    });

    test('labels', () {
      expect(SuggestedWeightStep.fine.stepIn(WeightUnit.lb), 1);
      expect(SuggestedWeightStep.coarse.stepIn(WeightUnit.lb), 5);
      expect(SuggestedWeightStep.usual.stepIn(WeightUnit.lb), isNull);
    });
  });

  group('the next and the previous weight', () {
    final grid = _kg(SuggestedWeightStep.whole);

    test('an increase is always an increase', () {
      expect(grid.above(30), 31);
      expect(grid.above(30.4), 31);
      expect(grid.above(17.5), 18);
    });

    test('a decrease never goes below zero', () {
      expect(grid.below(31), 30);
      expect(grid.below(1), 0);
      expect(grid.below(0), isNull);
    });

    test('a light weight is at least one step, never zero or below', () {
      expect(grid.nearest(0.3), 1);
      expect(grid.nearest(0), 0);
      expect(grid.nearest(-2), 0);
    });
  });

  group('on a bar, the picked step', () {
    WeightGrid bar(SuggestedWeightStep choice, {List<double>? plates}) =>
        WeightGrid(
          WeightUnit.kg,
          loading: PlateLoading.of(
            BarKind.barbell,
            plates == null
                ? const PlatesConfig()
                : PlatesConfig(plates: plates),
          ),
          choice: choice,
        );

    test('whole kilos win over the standard plates', () {
      final grid = bar(SuggestedWeightStep.whole);

      expect(grid.nearest(61), 61);
      expect(grid.above(60), 61);
      expect(grid.below(60), 59);
    });

    test('an EZ bar after 30 kg × 10 goes to 31 kg, not 32.5', () {
      // A lifter's skull crusher: 1 kg step picked, top of the range hit.
      final tips = tipsFor(
        plan(['8-10']),
        history: lastTime([(30, 10)]),
        grid: WeightGrid(
          WeightUnit.kg,
          loading: PlateLoading.of(BarKind.ezBar, const PlatesConfig()),
          choice: SuggestedWeightStep.whole,
        ),
      );

      expect(tips.of(SetType.working, 0)!.weight, 31);
    });

    test('automatic still rounds to what the plates make', () {
      final grid = bar(SuggestedWeightStep.usual);

      expect(grid.nearest(61), 60);
      expect(grid.above(60), 62.5);
    });

    test('plates the gym only assumes give way to the step', () {
      final grid = _kg(
        SuggestedWeightStep.whole,
        steps: PlateSteps(
          PlateLoading.of(BarKind.barbell, const PlatesConfig()),
          isStated: false,
        ),
      );

      expect(grid.nearest(61), 61);
    });

    test('plates the gym lists decide what the bar can make', () {
      final grid = _kg(
        SuggestedWeightStep.whole,
        steps: PlateSteps(
          PlateLoading.of(BarKind.barbell, const PlatesConfig()),
        ),
      );

      expect(grid.nearest(61), 60);
      expect(grid.above(60), 62.5);
    });

    test('listed small plates let the bar go in whole kilos', () {
      final grid = _kg(
        SuggestedWeightStep.whole,
        steps: PlateSteps(
          PlateLoading.of(
            BarKind.barbell,
            const PlatesConfig(plates: [20, 5, 1.25, 0.5]),
          ),
        ),
      );

      expect(grid.nearest(61), 61);
      expect(grid.above(61), 62);
    });
  });

  group('with the weights of a gym', () {
    test('weights the gym lists itself win over the step', () {
      final grid = _kg(
        SuggestedWeightStep.whole,
        steps: ListedWeights([15, 17.5, 20]),
      );

      expect(grid.nearest(18), 17.5);
      expect(grid.above(17.5), 20);
    });

    test('weights only assumed for the gym give way to the step', () {
      final grid = _kg(
        SuggestedWeightStep.whole,
        steps: ListedWeights([15, 17.5, 20], isStated: false),
      );

      expect(grid.nearest(18), 18);
    });

    test('with automatic, assumed weights still round as before', () {
      final grid = _kg(
        SuggestedWeightStep.usual,
        steps: ListedWeights([15, 17.5, 20], isStated: false),
      );

      expect(grid.nearest(18), 17.5);
    });
  });

  group('in the tips', () {
    final history = lastTime([(30, 8)]);
    final whole = _kg(SuggestedWeightStep.whole);

    test('a warm-up at 60 % of 30 kg is 18 kg, not 17.5', () {
      final usual = tipsFor(plan(['8-10'], warmups: 1), history: history);
      final tips = tipsFor(
        plan(['8-10'], warmups: 1),
        history: history,
        grid: whole,
      );

      expect(usual.of(SetType.warmup, 0)!.weight, 17.5);
      expect(tips.of(SetType.warmup, 0)!.weight, 18);
    });

    test('the top of the range last time: the next whole kilo up', () {
      final tips = tipsFor(
        plan(['8-10']),
        history: lastTime([(30, 10)]),
        grid: whole,
      );

      expect(tips.of(SetType.working, 0)!.weight, 31);
    });

    test('2.5 kg steps on the next weight up stay a raise', () {
      final tips = tipsFor(
        plan(['8-10']),
        history: lastTime([(30, 10)]),
        grid: _kg(SuggestedWeightStep.coarse),
      );

      expect(tips.of(SetType.working, 0)!.weight, 32.5);
    });
  });
}
