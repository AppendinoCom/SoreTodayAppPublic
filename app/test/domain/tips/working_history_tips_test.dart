import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/plates/plates_calculator.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';

import 'tips_support.dart';

SetTip? _tip(SlotTips tips, [int index = 0]) => tips.of(SetType.working, index);

void main() {
  group('from last time', () {
    test('top of the range reached: one step heavier', () {
      final tip = _tip(tipsFor(plan(['8-10']), history: lastTime([(50, 10)])))!;

      expect(tip.reason, TipReason.historyIncrease);
      expect(tip.weight, 52.5);
      expect(tip.change, 2.5);
      expect(tip.baseWeight, 50);
      expect(tip.baseReps, 10);
      expect(tip.repsOff, 0);
      expect((tip.repsMin, tip.repsMax), (8, 10));
      expect(tip.rir, 1);
    });

    test('reps over the range: the Epley weight for the top reps', () {
      // 100 x 12 has a one-rep max of 140, which is 105 x 10.
      final tip = _tip(
        tipsFor(plan(['8-10']), history: lastTime([(100, 12)])),
      )!;

      expect(tip.weight, 105);
      expect(tip.repsOff, 2);
    });

    test('the increase is at most four steps (10 kg)', () {
      // 20 x 40 would be worth 35 x 10.
      final tip = _tip(tipsFor(plan(['8-10']), history: lastTime([(20, 40)])))!;

      expect(tip.weight, 30);
    });

    test('the rules document example: 11 kg x 16 at a target of 8', () {
      // One-rep max 16.87 kg, 13.3 kg for 8 reps: the next step is 12.5.
      final tip = _tip(tipsFor(plan(['8']), history: lastTime([(11, 16)])))!;

      expect(tip.reason, TipReason.historyIncrease);
      expect(tip.weight, 12.5);
    });

    test('reps under the range: one step lighter', () {
      final tip = _tip(tipsFor(plan(['8-10']), history: lastTime([(50, 6)])))!;

      expect(tip.reason, TipReason.historyDecrease);
      expect(tip.weight, 47.5);
      expect(tip.change, -2.5);
      expect(tip.repsOff, -2);
    });

    test('reps inside the range: same weight, aim for the top', () {
      final tip = _tip(tipsFor(plan(['8-10']), history: lastTime([(50, 9)])))!;

      expect(tip.reason, TipReason.aimHigher);
      expect(tip.weight, 50);
      expect((tip.repsMin, tip.repsMax), (10, 10));
      expect(tip.baseReps, 9);
      expect(tip.change, 0);
    });

    test('a single rep target is both ends of the range', () {
      final sets = plan(['8']);

      expect(
        _tip(tipsFor(sets, history: lastTime([(50, 8)])))!.reason,
        TipReason.historyIncrease,
      );
      expect(
        _tip(tipsFor(sets, history: lastTime([(50, 7)])))!.reason,
        TipReason.historyDecrease,
      );
    });

    test('a rep target that is not a number gets no tip', () {
      final tips = tipsFor(plan(['to failure']), history: lastTime([(50, 12)]));

      expect(_tip(tips), isNull);
    });

    test('no history, no tip', () {
      expect(_tip(tipsFor(plan(['8-10']))), isNull);
    });

    test('a set logged without reps is no basis for a tip', () {
      final history = ExerciseHistory(
        sessions: [
          session(3, [logged(0, 50, null, daysAgo: 3)]),
        ],
      );

      expect(_tip(tipsFor(plan(['8-10']), history: history)), isNull);
    });

    test('each set is judged by its own history; a set without history '
        'does not silence the others (as it did in the old app)', () {
      final tips = tipsFor(
        plan(['8-10', '8-10', '8-10']),
        history: lastTime([(50, 10), (50, 9)]),
      );

      expect(_tip(tips, 0)!.reason, TipReason.historyIncrease);
      expect(_tip(tips, 1)!.reason, TipReason.aimHigher);
      expect(_tip(tips, 2), isNull);
    });

    test('the best earlier set counts, not the latest', () {
      final history = ExerciseHistory(
        sessions: [
          session(10, [logged(0, 60, 10, daysAgo: 10)]),
          session(3, [logged(0, 55, 7, daysAgo: 3)]),
        ],
      );

      final tip = _tip(tipsFor(plan(['8-10']), history: history))!;

      expect(tip.reason, TipReason.historyIncrease);
      expect(tip.weight, 62.5);
    });

    test('after "use as new reference" the older, heavier sets are '
        'forgotten', () {
      final history = ExerciseHistory(
        sessions: [
          session(10, [logged(0, 80, 10, daysAgo: 10)]),
          session(3, [logged(0, 60, 9, daysAgo: 3)]),
        ],
        resetAt: now.subtract(const Duration(days: 3)),
      );

      final tip = _tip(tipsFor(plan(['8-10']), history: history))!;

      expect(tip.reason, TipReason.aimHigher);
      expect(tip.weight, 60);
    });
  });

  group('rounding', () {
    test('a pound lifter gets 5 lb steps (the old app rounded the stored '
        'kilograms to 5)', () {
      const unit = WeightUnit.lb;
      final tip = _tip(
        tipsFor(
          plan(['8-10']),
          history: lastTime([(unit.toKg(135), 10)]),
          grid: const WeightGrid(unit),
        ),
      )!;

      expect(unit.fromKg(tip.weight!), 140);
      expect(unit.fromKg(tip.change!), 5);
    });

    test('a pound lifter goes up at most 20 lb at once', () {
      const unit = WeightUnit.lb;
      final tip = _tip(
        tipsFor(
          plan(['8-10']),
          history: lastTime([(unit.toKg(45), 40)]),
          grid: const WeightGrid(unit),
        ),
      )!;

      expect(unit.fromKg(tip.weight!), 65);
    });

    test('a weight off the grid is brought back onto it', () {
      final tip = _tip(tipsFor(plan(['8-10']), history: lastTime([(51, 10)])))!;

      expect(tip.weight, 52.5);
    });

    test('with a bar and plates the tip is a weight that can be loaded', () {
      final grid = WeightGrid(
        WeightUnit.kg,
        loading: PlateLoading.of(
          BarKind.barbell,
          const PlatesConfig(plates: [20, 10, 5]),
        ),
      );

      final up = _tip(
        tipsFor(plan(['8-10']), history: lastTime([(60, 10)]), grid: grid),
      )!;
      final down = _tip(
        tipsFor(plan(['8-10']), history: lastTime([(60, 5)]), grid: grid),
      )!;

      // The lightest pair of plates is 2 x 5 kg.
      expect(up.weight, 70);
      expect(down.weight, 50);
    });

    test('nothing lighter than the empty bar is suggested', () {
      final grid = WeightGrid(
        WeightUnit.kg,
        loading: PlateLoading.of(BarKind.barbell, const PlatesConfig()),
      );

      final tip = _tip(
        tipsFor(plan(['8-10']), history: lastTime([(20, 5)]), grid: grid),
      )!;

      expect(tip.reason, TipReason.historyDecrease);
      expect(tip.weight, 20);
    });
  });

  group('all sets to failure in one rep range', () {
    test('every set takes the heaviest suggested weight', () {
      final tips = tipsFor(
        plan(['8-10', '8-10', '8-10'], rir: 0),
        history: lastTime([(50, 10), (50, 8), (47.5, 6)]),
      );

      expect(_tip(tips, 0)!.reason, TipReason.historyIncrease);
      expect(_tip(tips, 0)!.weight, 52.5);
      expect(_tip(tips, 1)!.reason, TipReason.syncedToHeaviest);
      expect(_tip(tips, 1)!.weight, 52.5);
      expect(_tip(tips, 1)!.change, 2.5);
      expect(_tip(tips, 2)!.reason, TipReason.syncedToHeaviest);
      expect(_tip(tips, 2)!.weight, 52.5);
      expect(_tip(tips, 2)!.change, 5);
    });

    test('not when a set keeps reps in reserve', () {
      final tips = tipsFor([
        work('8-10', rir: 0),
        work('8-10', rir: 1),
      ], history: lastTime([(50, 10), (50, 8)]));

      expect(_tip(tips, 1)!.reason, TipReason.aimHigher);
      expect(_tip(tips, 1)!.weight, 50);
    });

    test('not when the rep ranges differ', () {
      final tips = tipsFor([
        work('6-8', rir: 0),
        work('8-10', rir: 0),
      ], history: lastTime([(60, 8), (50, 8)]));

      expect(_tip(tips, 1)!.reason, TipReason.aimHigher);
    });

    test('not for sets without a target RIR (the old app took a missing '
        'RIR for 0)', () {
      final tips = tipsFor(
        plan(['8-10', '8-10'], rir: null),
        history: lastTime([(50, 10), (50, 8)]),
      );

      expect(_tip(tips, 1)!.reason, TipReason.aimHigher);
    });

    test('not while a set has no history', () {
      final tips = tipsFor(
        plan(['8-10', '8-10'], rir: 0),
        history: lastTime([(50, 10)]),
      );

      expect(_tip(tips, 0)!.weight, 52.5);
      expect(_tip(tips, 1), isNull);
    });
  });
}
