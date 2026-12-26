import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';

import 'tips_support.dart';

SetTip? _tip(SlotTips tips, [int index = 1]) => tips.of(SetType.working, index);

LoggedSet _warmup(int index, num weight) =>
    logged(index, weight, 8, type: SetType.warmup);

void main() {
  group('from the previous set of today', () {
    final sets = plan(['8-10', '8-10'], rir: 0);

    test('the rules document example: 30 kg x 12 at 8-10 makes the next '
        'set 32.5 kg', () {
      // One-rep max 42 kg, 31.5 kg for 10 reps.
      final tip = _tip(tipsFor(sets, today: [logged(0, 30, 12)]))!;

      expect(tip.reason, TipReason.sessionIncrease);
      expect(tip.weight, 32.5);
      expect(tip.change, 2.5);
      expect(tip.repsOff, 2);
      expect(tip.baseReps, 12);
    });

    test('with RIR 2 or more the Epley weight is taken down 2.5 % per '
        'RIR', () {
      // 100 x 14 is worth 110 x 10.
      double? at(num? rir) => _tip(
        tipsFor(plan(['8-10', '8-10'], rir: rir), today: [logged(0, 100, 14)]),
      )!.weight;

      expect(at(0), 110);
      expect(at(1), 110);
      expect(at(2), 105);
    });

    test('a set without a target RIR is treated as RIR 2', () {
      final tip = _tip(
        tipsFor(plan(['8-10', '8-10'], rir: null), today: [logged(0, 100, 14)]),
      )!;

      expect(tip.weight, 105);
    });

    test('reps over the range always mean at least one step up', () {
      // 30 x 11 at RIR 2 works out to 29.2 kg.
      final tip = _tip(
        tipsFor(plan(['8-10', '8-10'], rir: 2), today: [logged(0, 30, 11)]),
      )!;

      expect(tip.weight, 32.5);
    });

    test('the rules document example: 2 reps under the range on an '
        'isolation lift takes 2.5 kg off', () {
      final tip = _tip(tipsFor(sets, today: [logged(0, 50, 6)]))!;

      expect(tip.reason, TipReason.sessionDecrease);
      expect(tip.weight, 47.5);
      expect(tip.change, -2.5);
      expect(tip.repsOff, -2);
    });

    test('a compound lift takes a whole step off per missing rep', () {
      final tip = _tip(
        tipsFor(sets, today: [logged(0, 50, 6)], isCompound: true),
      )!;

      expect(tip.weight, 45);
    });

    test('never under 80 % of the weight just used', () {
      final tip = _tip(
        tipsFor(sets, today: [logged(0, 50, 2)], isCompound: true),
      )!;

      expect(tip.weight, 40);
    });

    test('one missing rep on an isolation lift still goes a step down '
        '(the old app rounded it back to "-0 kg")', () {
      final tip = _tip(tipsFor(sets, today: [logged(0, 50, 7)]))!;

      expect(tip.reason, TipReason.sessionDecrease);
      expect(tip.weight, 47.5);
    });

    test('the rules document example: a heavier weight than last time, '
        'done in range, is kept for the next set', () {
      final tip = _tip(
        tipsFor(
          sets,
          history: lastTime([(30, 9), (32, 9)]),
          today: [logged(0, 35, 10)],
        ),
      )!;

      expect(tip.reason, TipReason.sessionCarry);
      expect(tip.weight, 35);
      expect(tip.baseWeight, 32);
      expect(tip.change, 3);
    });

    test('the top of the range hit exactly: one step up', () {
      final tip = _tip(
        tipsFor(
          sets,
          history: lastTime([(50, 9), (50, 9)]),
          today: [logged(0, 50, 10)],
        ),
      )!;

      expect(tip.reason, TipReason.sessionTopHit);
      expect(tip.weight, 52.5);
    });

    test('inside the range: same weight, aim for the top', () {
      final tip = _tip(
        tipsFor(
          sets,
          history: lastTime([(50, 9), (50, 8)]),
          today: [logged(0, 50, 9)],
        ),
      )!;

      expect(tip.reason, TipReason.aimHigher);
      expect(tip.weight, 50);
      expect((tip.repsMin, tip.repsMax), (10, 10));
      expect(tip.baseReps, 9);
    });

    test('works without any history', () {
      final tip = _tip(tipsFor(sets, today: [logged(0, 50, 9)]))!;

      expect(tip.reason, TipReason.aimHigher);
      expect(tip.weight, 50);
    });

    test('goes before what history says', () {
      final tip = _tip(
        tipsFor(
          sets,
          history: lastTime([(50, 10), (50, 10)]),
          today: [logged(0, 50, 5)],
        ),
      )!;

      expect(tip.reason, TipReason.sessionDecrease);
    });

    test('the first set has only history to go by', () {
      final tips = tipsFor(
        sets,
        history: lastTime([(50, 9), (50, 9)]),
        today: [logged(0, 60, 14)],
      );

      expect(_tip(tips, 0)!.reason, TipReason.aimHigher);
      expect(_tip(tips, 0)!.weight, 50);
    });

    test('the last set logged before counts, over a set left out', () {
      final three = plan(['8-10', '8-10', '8-10'], rir: 0);

      final afterBoth = tipsFor(
        three,
        today: [logged(0, 50, 13), logged(1, 55, 6)],
      );
      final secondLeftOut = tipsFor(three, today: [logged(0, 50, 13)]);

      expect(_tip(afterBoth, 2)!.reason, TipReason.sessionDecrease);
      expect(_tip(afterBoth, 2)!.baseWeight, 55);
      expect(_tip(secondLeftOut, 2)!.reason, TipReason.sessionIncrease);
      expect(_tip(secondLeftOut, 2)!.baseWeight, 50);
    });

    test('a set logged without reps or weight says nothing', () {
      final history = lastTime([(50, 9), (50, 9)]);

      for (final set in [logged(0, 60, null), logged(0, null, 12)]) {
        final tip = _tip(tipsFor(sets, history: history, today: [set]))!;

        expect(tip.reason, TipReason.aimHigher);
        expect(tip.baseWeight, 50);
      }
    });

    test('sets with different rep ranges are not compared with each '
        'other (the old app carried a top set\'s weight to the back-off '
        'set)', () {
      final tips = tipsFor(
        [work('4-6', rir: 0), work('8-10', rir: 0)],
        history: lastTime([(100, 5), (80, 9)]),
        today: [logged(0, 105, 6)],
      );

      expect(_tip(tips)!.reason, TipReason.aimHigher);
      expect(_tip(tips)!.weight, 80);
    });

    test('rep targets that are not numbers get no tip from today', () {
      final tips = tipsFor(
        plan(['AMRAP', 'AMRAP'], rir: 0),
        today: [logged(0, 50, 20)],
      );

      expect(_tip(tips), isNull);
    });
  });

  group('from the warm-ups of today', () {
    // Last time 50 kg x 9 in both sets: "aim higher" from history, and
    // warm-up tips of 25 and 35 kg.
    final history = lastTime([(50, 9), (50, 9)]);
    List<PlannedSet> sets({num? rir = 1}) =>
        plan(['8-10', '8-10'], warmups: 2, rir: rir);

    test('warm-ups much heavier than suggested raise the working sets', () {
      final tips = tipsFor(sets(), history: history, today: [_warmup(1, 42.5)]);
      final tip = _tip(tips, 0)!;

      // 42.5 instead of 35 is 1.21 times: 60.7 kg.
      expect(tip.reason, TipReason.warmupIncrease);
      expect(tip.weight, 60);
      expect(tip.change, 10);
      expect(tip.factor, closeTo(1.214, 0.001));
      expect(_tip(tips)!.weight, 60);
    });

    test('warm-ups much lighter lower them', () {
      final tip = _tip(
        tipsFor(sets(), history: history, today: [_warmup(1, 27.5)]),
        0,
      )!;

      // 27.5 instead of 35: 39.3 kg.
      expect(tip.reason, TipReason.warmupDecrease);
      expect(tip.weight, 40);
      expect(tip.change, -10);
    });

    test('warm-ups within 10 % of their tips change nothing, so rounding '
        'never looks like strength', () {
      for (final weight in [32.5, 35, 37.5, 38.5]) {
        final tip = _tip(
          tipsFor(sets(), history: history, today: [_warmup(1, weight)]),
          0,
        )!;

        expect(tip.reason, TipReason.aimHigher, reason: 'after $weight kg');
        expect(tip.weight, 50);
      }
    });

    test('at RIR 2 only 90 % of the change is taken', () {
      double? at(num? rir) => _tip(
        tipsFor(
          sets(rir: rir),
          history: history,
          today: [_warmup(1, 50)],
        ),
        0,
      )!.weight;

      // 50 instead of 35: 71.4 kg, rounded to 72.5; 90 % of the change
      // gives 70.25.
      expect(at(1), 72.5);
      expect(at(2), 70);
      expect(at(null), 70);
    });

    test('the last warm-up logged is the one compared', () {
      final tips = tipsFor(
        sets(),
        history: history,
        today: [_warmup(0, 40), _warmup(1, 35)],
      );

      expect(_tip(tips, 0)!.reason, TipReason.aimHigher);
    });

    test('the first warm-up counts while it is the only one logged', () {
      final tips = tipsFor(sets(), history: history, today: [_warmup(0, 30)]);

      // 30 instead of 25 is 1.2 times.
      expect(_tip(tips, 0)!.reason, TipReason.warmupIncrease);
      expect(_tip(tips, 0)!.weight, 60);
    });

    test('a change that rounds away leaves the tip alone', () {
      final tips = tipsFor(
        plan(['8-10'], warmups: 2),
        history: lastTime([(10, 9)]),
        today: [_warmup(1, 8.4)],
      );

      // 8.4 instead of 7.5 is 1.12 times: 11.2 kg, which rounds to 10.
      expect(_tip(tips, 0)!.reason, TipReason.aimHigher);
    });

    test('they top a history increase only when they ask for more', () {
      final increase = lastTime([(50, 10), (50, 10)]);

      final heavier = tipsFor(
        sets(),
        history: increase,
        today: [_warmup(1, 45)],
      );
      final lighter = tipsFor(
        sets(),
        history: increase,
        today: [_warmup(1, 28)],
      );

      // 45 instead of 35: 64.3 kg, more than the 52.5 from history.
      expect(_tip(heavier, 0)!.reason, TipReason.warmupIncrease);
      expect(_tip(heavier, 0)!.weight, 65);
      expect(_tip(lighter, 0)!.reason, TipReason.historyIncrease);
      expect(_tip(lighter, 0)!.weight, 52.5);
    });

    test('they do not undo a history decrease', () {
      final tips = tipsFor(
        sets(),
        history: lastTime([(50, 6), (50, 6)]),
        today: [_warmup(1, 45)],
      );

      expect(_tip(tips, 0)!.reason, TipReason.historyDecrease);
      expect(_tip(tips, 0)!.weight, 47.5);
    });

    test('a first set without history takes its weight from them', () {
      final tips = tipsFor(
        sets(),
        history: ExerciseHistory(
          sessions: [
            session(3, [logged(1, 50, 9, daysAgo: 3)]),
          ],
        ),
        today: [_warmup(1, 45)],
      );

      expect(_tip(tips, 0)!.reason, TipReason.warmupBased);
      expect(_tip(tips, 0)!.weight, 65);
      expect(_tip(tips, 0)!.baseWeight, isNull);
      expect(_tip(tips, 1)!.reason, TipReason.warmupIncrease);
    });

    test('what the previous working set says goes before them', () {
      final tips = tipsFor(
        sets(),
        history: history,
        today: [_warmup(1, 45), logged(0, 65, 5)],
      );

      expect(_tip(tips, 0)!.reason, TipReason.warmupIncrease);
      expect(_tip(tips, 1)!.reason, TipReason.sessionDecrease);
    });

    test('are compared against the projected working weight, as the '
        'warm-up tips were', () {
      // 100 x 12 projects 105 kg: the second warm-up tip is 72.5, so 72.5
      // done is on the tip, though it is over 70 % of the old 100 kg.
      final tips = tipsFor(
        plan(['8-10'], warmups: 2),
        history: lastTime([(100, 12)]),
        today: [_warmup(1, 72.5)],
      );

      expect(tips.of(SetType.warmup, 1)!.weight, 72.5);
      expect(_tip(tips, 0)!.reason, TipReason.historyIncrease);
      expect(_tip(tips, 0)!.weight, 105);
    });
  });
}
