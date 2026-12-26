import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/previous_performance.dart';
import 'package:soretoday/domain/model/week_kind.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/weight_step.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';

import 'tips_support.dart';

LoggedSet _warm(int index, num weight, int reps, {int daysAgo = 3}) =>
    logged(index, weight, reps, type: SetType.warmup, daysAgo: daysAgo);

/// One session [daysAgo] with these warm-ups and one working set, each
/// as (weight, reps).
PreviousPerformance _day(
  List<(num, int)> warmups,
  (num, int) working, {
  int daysAgo = 3,
  WeekKind weekKind = WeekKind.normal,
}) => PreviousPerformance(
  at: now.subtract(Duration(days: daysAgo, hours: 1)),
  weekKind: weekKind,
  sets: [
    for (final (index, (weight, reps)) in warmups.indexed)
      _warm(index, weight, reps, daysAgo: daysAgo),
    logged(0, working.$1, working.$2, daysAgo: daysAgo),
  ],
);

List<(double?, int?)> _warmups(SlotTips tips, int count) => [
  for (var i = 0; i < count; i++)
    (tips.of(SetType.warmup, i)?.weight, tips.of(SetType.warmup, i)?.repsMax),
];

void main() {
  group('a warm-up done before follows the lifter', () {
    test('their weights and reps, off the step as they were', () {
      final history = ExerciseHistory(
        sessions: [
          _day([(27, 10), (52, 4)], (70, 8)),
        ],
      );

      final tips = tipsFor(plan(['8-10'], warmups: 2), history: history);

      expect(_warmups(tips, 2), [(27, 10), (52, 4)]);
      expect(tips.of(SetType.warmup, 1)!.reason, TipReason.warmupHistory);
      expect(tips.of(SetType.warmup, 1)!.repsMin, 4);
    });

    test('moved in proportion to the working weight', () {
      // 100 × 10 at 6-8: the first set goes to 105 kg, 5 % heavier.
      final history = ExerciseHistory(
        sessions: [
          _day([(50, 8), (80, 3)], (100, 10)),
        ],
      );

      final tips = tipsFor(plan(['6-8'], warmups: 2), history: history);

      expect(tips.of(SetType.working, 0)!.weight, 105);
      expect(_warmups(tips, 2), [(52.5, 8), (85, 3)]);
      expect(tips.of(SetType.warmup, 0)!.factor, closeTo(1.05, 1e-9));
      expect(tips.of(SetType.warmup, 0)!.baseWeight, 50);
    });

    test('from the latest normal session', () {
      final history = ExerciseHistory(
        sessions: [
          _day([(35, 10)], (80, 8), daysAgo: 9),
          _day([(40, 6)], (80, 8), daysAgo: 6),
          _day([(30, 12)], (60, 8), weekKind: WeekKind.intro),
        ],
      );

      final tips = tipsFor(plan(['8-10'], warmups: 1), history: history);

      expect(_warmups(tips, 1), [(40, 6)]);
    });

    test('lighter in a deload, with the working sets', () {
      final history = ExerciseHistory(
        sessions: [
          _day([(50, 8)], (100, 8)),
        ],
      );

      final tips = tipsFor(
        plan(['8-10'], warmups: 1, rir: 3),
        history: history,
        week: deloadWeek,
      );

      expect(tips.of(SetType.working, 0)!.weight, 80);
      expect(_warmups(tips, 1), [(40, 8)]);
    });

    test('a position never warmed up at is a share of the weight', () {
      final history = ExerciseHistory(
        sessions: [
          _day([(30, 10)], (100, 8)),
        ],
      );

      final tips = tipsFor(plan(['8-10'], warmups: 2), history: history);

      expect(_warmups(tips, 2), [(30, 10), (70, 6)]);
      expect(tips.of(SetType.warmup, 1)!.reason, TipReason.warmup);
    });
  });

  group('a warm-up done before, with whole kilos picked', () {
    const whole = WeightGrid(WeightUnit.kg, choice: SuggestedWeightStep.whole);

    // Bug 2026-12-17: close-grip lat pulldown, warm-ups 27.5 × 10 and
    // 40 × 8 before a working weight that holds at 65 kg; with a 1 kg
    // step the tip was 27.5 again.
    test('goes to the step when it was off it', () {
      final history = ExerciseHistory(
        sessions: [
          _day([(27.5, 10), (40, 8)], (65, 9)),
        ],
      );

      final tips = tipsFor(
        plan(['8-10'], warmups: 2),
        history: history,
        grid: whole,
      );

      expect(_warmups(tips, 2), [(28, 10), (40, 8)]);
    });

    test('stays as it was when it is on the step', () {
      final history = ExerciseHistory(
        sessions: [
          _day([(27, 10), (52, 4)], (70, 8)),
        ],
      );

      final tips = tipsFor(
        plan(['8-10'], warmups: 2),
        history: history,
        grid: whole,
      );

      expect(_warmups(tips, 2), [(27, 10), (52, 4)]);
    });
  });

  group('today\'s warm-ups against the lifter\'s own', () {
    final history = ExerciseHistory(
      sessions: [
        _day([(20, 10), (52, 4)], (100, 8)),
      ],
    );

    test('a heavier first warm-up moves the rest along, keeping reps', () {
      final tips = tipsFor(
        plan(['8-10'], warmups: 2),
        history: history,
        today: [_warm(0, 26, 10, daysAgo: 0)],
      );
      final tip = tips.of(SetType.warmup, 1)!;

      // 26 / 20 = 1.3: the working weight goes to 130 kg (strong
      // warm-ups), and the next warm-up with it, 52 kg × 1.3.
      expect(tips.of(SetType.working, 0)!.weight, 130);
      expect((tip.weight, tip.repsMin, tip.repsMax), (67.5, 4, 4));
    });

    test('after a break a heavier warm-up rescales the next only', () {
      final tips = tipsFor(
        plan(['8-10'], warmups: 2),
        history: history,
        today: [_warm(0, 26, 10, daysAgo: 0)],
        lastTrainedAt: now.subtract(const Duration(days: 20)),
      );
      final tip = tips.of(SetType.warmup, 1)!;

      expect(tips.of(SetType.working, 0)!.weight, 100);
      expect(tip.reason, TipReason.warmupAdjusted);
      expect((tip.weight, tip.repsMin, tip.repsMax), (67.5, 4, 4));
      expect(tip.baseReps, 4);
    });

    test('the usual ramp leaves the working weight alone', () {
      // A share would have expected 50 kg for the first warm-up: 20 kg
      // read as "lighter warm-ups today".
      final tips = tipsFor(
        plan(['8-10'], warmups: 2),
        history: history,
        today: [_warm(0, 20, 10, daysAgo: 0), _warm(1, 52, 4, daysAgo: 0)],
      );

      expect(tips.of(SetType.working, 0)!.reason, TipReason.aimHigher);
      expect(tips.of(SetType.working, 0)!.weight, 100);
    });
  });
}
