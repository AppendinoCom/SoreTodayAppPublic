import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/tips/warmup_tips.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';

import 'tips_support.dart';

List<double?> _weights(SlotTips tips, int count) => [
  for (var i = 0; i < count; i++) tips.of(SetType.warmup, i)?.weight,
];

List<(int?, int?)> _reps(SlotTips tips, int count) => [
  for (var i = 0; i < count; i++)
    (tips.of(SetType.warmup, i)?.repsMin, tips.of(SetType.warmup, i)?.repsMax),
];

LoggedSet _warmup(int index, num weight) =>
    logged(index, weight, 8, type: SetType.warmup);

void main() {
  // 100 kg x 8 last time at 8-10 reps: the working weight stays 100.
  final history = lastTime([(100, 8)]);

  group('shares of the working weight', () {
    test('one warm-up: 60 %', () {
      final tips = tipsFor(plan(['8-10'], warmups: 1), history: history);

      expect(_weights(tips, 1), [60]);
      expect(_reps(tips, 1), [(6, 10)]);
      expect(tips.of(SetType.warmup, 0)!.reason, TipReason.warmup);
      expect(tips.of(SetType.warmup, 0)!.factor, 0.6);
    });

    test('two warm-ups: 50 and 70 %', () {
      final tips = tipsFor(plan(['8-10'], warmups: 2), history: history);

      expect(_weights(tips, 2), [50, 70]);
      expect(_reps(tips, 2), [(6, 10), (4, 6)]);
    });

    test('three warm-ups: 45, 65 and 85 %', () {
      final tips = tipsFor(plan(['8-10'], warmups: 3), history: history);

      expect(_weights(tips, 3), [45, 65, 85]);
      expect(_reps(tips, 3), [(6, 10), (4, 6), (3, 4)]);
    });

    test('four warm-ups: 45, 60, 75 and 85 %', () {
      final tips = tipsFor(plan(['8-10'], warmups: 4), history: history);

      expect(_weights(tips, 4), [45, 60, 75, 85]);
      expect(_reps(tips, 4), [(6, 10), (4, 6), (3, 5), (2, 4)]);
    });

    test('a fifth and later warm-up repeat the fourth', () {
      final tips = tipsFor(plan(['8-10'], warmups: 6), history: history);

      expect(_weights(tips, 6), [45, 60, 75, 85, 85, 85]);
      expect(_reps(tips, 6).last, (2, 4));
      expect(warmupShare(9, 8), 0.85);
    });

    test('weights are rounded to the step', () {
      final tips = tipsFor(
        plan(['8-10'], warmups: 3),
        history: lastTime([(55, 8)]),
      );

      // 24.75, 35.75 and 46.75 kg.
      expect(_weights(tips, 3), [25, 35, 47.5]);
    });

    test('without history there is nothing to suggest', () {
      final tips = tipsFor(plan(['8-10'], warmups: 2));

      expect(_weights(tips, 2), [null, null]);
    });

    test('are counted from the first working set that has history', () {
      final tips = tipsFor(
        plan(['8-10', '8-10'], warmups: 1),
        history: ExerciseHistory(
          sessions: [
            session(3, [logged(1, 80, 8, daysAgo: 3)]),
          ],
        ),
      );

      expect(_weights(tips, 1), [47.5]);
    });

    test('are counted from the first working set, not the heaviest', () {
      final tips = tipsFor(
        plan(['8-10', '8-10'], warmups: 1),
        history: lastTime([(80, 8), (100, 8)]),
      );

      expect(_weights(tips, 1), [47.5]);
    });
  });

  group('projected working weight', () {
    test('more reps than the target last time: warm up for the heavier '
        'weight Epley gives', () {
      // 100 x 12 is worth 105 x 10.
      final tips = tipsFor(
        plan(['8-10'], warmups: 3),
        history: lastTime([(100, 12)]),
      );

      expect(_weights(tips, 3), [47.5, 67.5, 90]);
    });

    test('the rules document example: 11 kg x 16 at a target of 8', () {
      // One-rep max 16.87 kg, 13.3 kg for 8 reps, rounded to 12.5.
      final tips = tipsFor(
        plan(['8'], warmups: 1),
        history: lastTime([(11, 16)]),
      );

      expect(_weights(tips, 1), [7.5]);
    });

    test('exactly the top reps project nothing heavier', () {
      final tips = tipsFor(
        plan(['8-10'], warmups: 1),
        history: lastTime([(100, 10)]),
      );

      expect(_weights(tips, 1), [60]);
    });

    test('a rep target that is not a number projects nothing', () {
      final tips = tipsFor(
        plan(['AMRAP'], warmups: 1),
        history: lastTime([(100, 20)]),
      );

      expect(_weights(tips, 1), [60]);
    });
  });

  group('deload', () {
    test('RIR 3 warms up for 80 % of the weight', () {
      final tips = tipsFor(
        plan(['8-10'], warmups: 2, rir: 3),
        history: history,
        week: deloadWeek,
      );

      expect(_weights(tips, 2), [40, 55]);
    });

    test('RIR 4 for 70 %, RIR 5 and more for 60 %', () {
      List<double?> at(num rir) => _weights(
        tipsFor(
          plan(['8-10'], warmups: 1, rir: rir),
          history: history,
          week: deloadWeek,
        ),
        1,
      );

      // 60 % of 70, 60 and 60 kg.
      expect(at(4), [42.5]);
      expect(at(5), [35]);
      expect(at(7), [35]);
    });

    test('the highest RIR of the working sets decides', () {
      final tips = tipsFor(
        [warm(), work('8-10', rir: 1), work('8-10', rir: 3)],
        history: lastTime([(100, 8), (100, 8)]),
        week: deloadWeek,
      );

      expect(_weights(tips, 1), [47.5]);
    });

    test('nothing is projected up in a deload', () {
      final tips = tipsFor(
        plan(['8-10'], warmups: 1, rir: 3),
        history: lastTime([(100, 12)]),
        week: deloadWeek,
      );

      expect(_weights(tips, 1), [47.5]);
    });
  });

  group('after a warm-up was logged', () {
    // Tips of 25, 35 and 47.5 kg.
    final history = lastTime([(55, 8)]);
    final sets = plan(['8-10'], warmups: 3);

    test('much heavier than its tip: the later warm-ups go up with it', () {
      final tips = tipsFor(sets, history: history, today: [_warmup(0, 40)]);

      // 40 instead of 25 is 1.6 times: 56 and 76 kg, rounded.
      expect(_weights(tips, 3), [25, 55, 75]);
      final second = tips.of(SetType.warmup, 1)!;
      expect(second.reason, TipReason.warmupAdjusted);
      expect(second.baseWeight, 35);
      expect(second.change, 20);
    });

    test('much lighter: they go down with it', () {
      final tips = tipsFor(sets, history: history, today: [_warmup(0, 20)]);

      expect(_weights(tips, 3), [25, 27.5, 37.5]);
    });

    test('within 10 % of the tip nothing changes', () {
      for (final weight in [22.5, 25, 26, 27.5]) {
        final tips = tipsFor(
          sets,
          history: history,
          today: [_warmup(0, weight)],
        );

        expect(_weights(tips, 3), [25, 35, 47.5], reason: 'after $weight kg');
        expect(tips.of(SetType.warmup, 1)!.reason, TipReason.warmup);
      }
    });

    test('the last warm-up logged before the set is the one that counts', () {
      final tips = tipsFor(
        sets,
        history: history,
        today: [_warmup(0, 40), _warmup(1, 35)],
      );

      // The second warm-up was back on its plain tip.
      expect(tips.of(SetType.warmup, 2)!.weight, 47.5);
      expect(tips.of(SetType.warmup, 2)!.reason, TipReason.warmup);
    });

    test('a warm-up logged without a weight changes nothing', () {
      final tips = tipsFor(
        sets,
        history: history,
        today: [logged(0, null, 8, type: SetType.warmup)],
      );

      expect(_weights(tips, 3), [25, 35, 47.5]);
    });
  });
}
