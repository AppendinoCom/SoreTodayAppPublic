import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/week_kind.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';

import 'tips_support.dart';

SetTip? _tip(SlotTips tips, [int index = 0]) => tips.of(SetType.working, index);

void main() {
  group('deload', () {
    final history = lastTime([(100, 10), (100, 10)]);

    test('RIR 3 is 80 % of the usual weight (the rules document; the old '
        'code took 90 %)', () {
      final tips = tipsFor(
        plan(['8-10', '8-10'], rir: 3),
        history: history,
        week: deloadWeek,
      );
      final tip = _tip(tips)!;

      expect(tips.deloadRir, 3);
      expect(tip.reason, TipReason.deload);
      expect(tip.weight, 80);
      expect(tip.factor, closeTo(0.8, 1e-9));
      expect(tip.baseWeight, 100);
    });

    test('with effort hidden the plan\'s sets carry no RIR, yet a week '
        'lighter than the one before still reads as a deload by the stored '
        'targets, each set by its own', () {
      final tips = tipsFor(
        plan(['8-10', '8-10'], rir: null),
        history: history,
        week: deloadWeek.withStoredRirs(const [3, 4]),
      );

      expect(tips.easyWeek, WeekKind.deload);
      expect(_tip(tips, 0)!.reason, TipReason.deload);
      expect(_tip(tips, 0)!.weight, 80);
      expect(_tip(tips, 1)!.weight, 70);
      // Without the stored targets the same week is not guessed a deload.
      expect(
        tipsFor(
          plan(['8-10', '8-10']),
          history: history,
          week: deloadWeek,
        ).easyWeek,
        isNull,
      );
    });

    test('RIR 4 is 70 %, RIR 5 and more 60 %', () {
      double? at(num rir) => _tip(
        tipsFor(
          plan(['8-10'], rir: rir),
          history: history,
          week: deloadWeek,
        ),
      )!.weight;

      expect(at(4), 70);
      expect(at(5), 60);
      expect(at(8), 60);
    });

    test('each set goes by its own RIR', () {
      final tips = tipsFor(
        [work('8-10', rir: 3), work('8-10', rir: 4)],
        history: history,
        week: deloadWeek,
      );

      expect(tips.deloadRir, 4);
      expect(_tip(tips, 0)!.weight, 80);
      expect(_tip(tips, 1)!.weight, 70);
    });

    test('a set under RIR 3 in a deload keeps its usual weight (the old '
        'app suggested 110 to 120 % for it)', () {
      final tips = tipsFor(
        [work('8-10', rir: 1), work('8-10'), work('8-10', rir: 3)],
        history: lastTime([(100, 10), (100, 10), (100, 10)]),
        week: deloadWeek,
      );

      expect(_tip(tips, 0)!.reason, TipReason.deload);
      expect(_tip(tips, 0)!.weight, 100);
      expect(_tip(tips, 1)!.weight, 100);
      expect(_tip(tips, 2)!.weight, 80);
    });

    test('nothing is increased, whatever was done last time or today', () {
      final tips = tipsFor(
        plan(['8-10', '8-10'], rir: 3),
        history: history,
        today: [logged(0, 80, 15)],
        week: deloadWeek,
      );

      expect(_tip(tips, 1)!.reason, TipReason.deload);
      expect(_tip(tips, 1)!.weight, 80);
    });

    test('a deload is never reported as a break', () {
      final tips = tipsFor(
        plan(['8-10'], rir: 3),
        history: lastTime([(100, 10)], daysAgo: 30),
        week: deloadWeek,
      );

      expect(tips.breakDays, isNull);
      expect(_tip(tips)!.reason, TipReason.deload);
    });

    test('what was lifted in a deload is not the reference afterwards', () {
      final history = ExerciseHistory(
        sessions: [
          session(10, [logged(0, 100, 10, rir: 1, daysAgo: 10)]),
          session(3, [logged(0, 80, 10, rir: 3, daysAgo: 3)]),
        ],
      );

      final tips = tipsFor(plan(['8-10']), history: history);

      expect(tips.deloadRir, isNull);
      expect(_tip(tips)!.baseWeight, 100);
      expect(_tip(tips)!.weight, 102.5);
    });

    test('an ordinary week has no deload', () {
      final tips = tipsFor(
        plan(['8-10'], rir: 2),
        history: history,
        week: const WeekEffort(previousRir: 0),
      );

      expect(tips.deloadRir, isNull);
    });

    test('a light first week of a program is no deload: its usual weight, '
        'no banner', () {
      // An intro week at RIR 3 that tightens later; nothing came before it.
      final tips = tipsFor(plan(['8-10', '8-10'], rir: 3), history: history);

      expect(tips.deloadRir, isNull);
      expect(_tip(tips)!.reason, isNot(TipReason.deload));
      expect(_tip(tips)!.weight, greaterThanOrEqualTo(100));
    });

    test('a light week as hard as the one before is no deload', () {
      final tips = tipsFor(
        plan(['8-10'], rir: 3),
        history: history,
        week: const WeekEffort(previousRir: 3),
      );

      expect(tips.deloadRir, isNull);
    });

    test('a week the program names a deload is one, even without an easier '
        'week before', () {
      final tips = tipsFor(
        plan(['8-10'], rir: 3),
        history: history,
        week: const WeekEffort(kind: WeekKind.deload, isKindSet: true),
      );

      expect(tips.deloadRir, 3);
      expect(tips.easyWeek, WeekKind.deload);
      expect(_tip(tips)!.weight, 80);
    });

    test('a marked deload goes lighter even when the plan keeps RIR 1', () {
      final tips = tipsFor(
        plan(['8-10'], rir: 1),
        history: history,
        week: const WeekEffort(kind: WeekKind.deload, isKindSet: true),
      );

      expect(tips.deloadRir, 1);
      expect(_tip(tips)!.reason, TipReason.deload);
      expect(_tip(tips)!.weight, 80);
    });

    test('a lighter week marked normal is no deload', () {
      final tips = tipsFor(
        plan(['8-10'], rir: 4),
        history: history,
        week: const WeekEffort(previousRir: 1, isKindSet: true),
      );

      expect(tips.deloadRir, isNull);
      expect(tips.easyWeek, isNull);
    });
  });

  group('break in training', () {
    test('more than ten days: the last weight again, no increase', () {
      final tips = tipsFor(
        plan(['8-10']),
        history: lastTime([(50, 12)], daysAgo: 11),
      );
      final tip = _tip(tips)!;

      expect(tips.breakDays, 11);
      expect(tip.reason, TipReason.afterBreak);
      expect(tip.weight, 50);
      expect(tip.change, 0);
      expect((tip.repsMin, tip.repsMax), (8, 10));
    });

    test('ten days is not a break', () {
      final tips = tipsFor(
        plan(['8-10']),
        history: lastTime([(50, 10)], daysAgo: 9),
      );

      expect(tips.breakDays, isNull);
      expect(_tip(tips)!.reason, TipReason.historyIncrease);
    });

    test('counts from the last training of anything: an exercise not '
        'planned for weeks is no break', () {
      final tips = tipsFor(
        plan(['8-10']),
        history: lastTime([(50, 10)], daysAgo: 40),
        lastTrainedAt: now.subtract(const Duration(days: 2)),
      );

      expect(tips.breakDays, isNull);
      expect(_tip(tips)!.reason, TipReason.historyIncrease);
    });

    test('a long time since any training is a break even for an exercise '
        'never done', () {
      final tips = tipsFor(
        plan(['8-10']),
        lastTrainedAt: now.subtract(const Duration(days: 21)),
      );

      expect(tips.breakDays, 21);
      expect(_tip(tips), isNull);
    });

    test('warm-ups are counted from the last weight, not a projected one', () {
      final tips = tipsFor(
        plan(['8-10'], warmups: 1),
        history: lastTime([(100, 12)], daysAgo: 14),
      );

      expect(tips.of(SetType.warmup, 0)!.weight, 60);
    });

    test('what is done today still counts after a break', () {
      final tips = tipsFor(
        plan(['8-10', '8-10']),
        history: lastTime([(50, 10), (50, 10)], daysAgo: 14),
        today: [logged(0, 50, 13)],
      );

      expect(_tip(tips, 0)!.reason, TipReason.afterBreak);
      expect(_tip(tips, 1)!.reason, TipReason.sessionIncrease);
    });

    test('today\'s warm-ups do not raise the weights after a break', () {
      final tips = tipsFor(
        plan(['8-10'], warmups: 1),
        history: lastTime([(50, 9)], daysAgo: 14),
        today: [logged(0, 45, 8, type: SetType.warmup)],
      );

      expect(_tip(tips)!.reason, TipReason.afterBreak);
      expect(_tip(tips)!.weight, 50);
    });
  });
}
