import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/progression/progression_rule.dart';
import 'package:soretoday/domain/progression/rule_step.dart';
import 'package:soretoday/domain/tips/readiness_tips.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

import 'tips_support.dart';

SlotTips _tips(
  List<PlannedSet> plan, {
  required ReadinessEase ease,
  ExerciseHistory history = const ExerciseHistory(),
  List<LoggedSet> today = const [],
  ProgressionRule rule = ProgressionRule.none,
  WeekEffort week = WeekEffort.none,
  DateTime? lastTrainedAt,
  bool isBodyweight = false,
}) => suggestSets(
  plan: plan,
  grid: kgGrid,
  now: now,
  logged: today,
  history: history,
  lastTrainedAt: lastTrainedAt,
  week: week,
  rule: rule,
  isBodyweight: isBodyweight,
  ease: ease,
);

SetTip _working(SlotTips tips, int index) => tips.of(SetType.working, index)!;

/// Rule 4a of the tips (docs/wellness/READINESS_PLAN.md §11.4.2), with the
/// worked examples of §11.4.4.
void main() {
  group('§11.4.4', () {
    test('hold, double progression: the step up is last time\'s weight', () {
      final tips = _tips(
        plan(['8-10', '8-10', '8-10'], rir: 2),
        history: lastTime([(80, 10), (80, 10), (80, 10)]),
        rule: ProgressionRule.doubleProgression,
        ease: ReadinessEase.hold,
      );
      for (var index = 0; index < 3; index++) {
        final tip = _working(tips, index);
        expect(tip.weight, 80);
        expect((tip.repsMin, tip.repsMax), (8, 10));
        expect(tip.reason, TipReason.readinessHold);
        expect(tip.rule!.outcome, RuleOutcome.up);
      }
      // Without Readiness the rule asks for 82.5 × 8.
      final ordinary = _tips(
        plan(['8-10', '8-10', '8-10'], rir: 2),
        history: lastTime([(80, 10), (80, 10), (80, 10)]),
        rule: ProgressionRule.doubleProgression,
        ease: ReadinessEase.none,
      );
      expect(_working(ordinary, 0).weight, 82.5);
    });

    test('hold, climb kept: same weight, one more rep, as the rule', () {
      final tips = _tips(
        plan(['8-10', '8-10', '8-10'], rir: 2),
        history: lastTime([(80, 9), (80, 9), (80, 8)]),
        rule: ProgressionRule.doubleProgression,
        ease: ReadinessEase.hold,
      );
      final tip = _working(tips, 0);
      expect(tip.weight, 80);
      expect((tip.repsMin, tip.repsMax), (9, 9));
      expect(tip.reason, TipReason.rule);
    });

    test('lighter, linear with RIR: the applied plan\'s sets and RIR, '
        'last time\'s weight', () {
      // The plan as applied: 3 × 5 RIR 2 became 2 × 5 RIR 3.
      final tips = _tips(
        plan(['5', '5'], rir: 3),
        history: lastTime([(100, 5), (100, 5), (100, 5)]),
        rule: ProgressionRule.linear,
        ease: ReadinessEase.lighter,
      );
      expect(tips.sets, hasLength(2));
      for (var index = 0; index < 2; index++) {
        final tip = _working(tips, index);
        expect(tip.weight, 100);
        expect(tip.rir, 3);
        expect(tip.reason, TipReason.readinessHold);
      }
    });

    test('lighter, no RIR target: 95 % of last time\'s weight', () {
      final tips = _tips(
        plan(['8', '8'], rir: null),
        history: lastTime([(100, 8), (100, 8), (100, 8)]),
        ease: ReadinessEase.lighter,
      );
      for (var index = 0; index < 2; index++) {
        final tip = _working(tips, index);
        expect(tip.weight, 95);
        expect((tip.repsMin, tip.repsMax), (8, 8));
        expect(tip.reason, TipReason.readinessLighter);
      }
    });

    test('lighter, small load: 17.5 kg is under 90 %, the weight is held', () {
      final tips = _tips(
        plan(['10'], rir: null),
        history: lastTime([(20, 10)]),
        ease: ReadinessEase.lighter,
      );
      final tip = _working(tips, 0);
      expect(tip.weight, 20);
      expect(tip.reason, TipReason.readinessHold);
    });

    test(
      'hold, today\'s sets count: a set far over its range goes heavier',
      () {
        final tips = _tips(
          plan(['8-10', '8-10'], rir: 2),
          history: lastTime([(80, 10), (80, 10)]),
          today: [logged(0, 80, 13)],
          ease: ReadinessEase.hold,
        );
        final next = _working(tips, 1);
        expect(next.reason, TipReason.sessionIncrease);
        expect(next.weight, greaterThan(80));
      },
    );

    test('lighter, today\'s sets do not raise: same weight, aim higher', () {
      final tips = _tips(
        plan(['8-10', '8-10'], rir: 2),
        history: lastTime([(95, 10), (95, 10)]),
        today: [logged(0, 95, 12)],
        ease: ReadinessEase.lighter,
      );
      final next = _working(tips, 1);
      expect(next.weight, 95);
      expect(next.reason, TipReason.aimHigher);
      expect((next.repsMin, next.repsMax), (10, 10));
    });

    test('deload wins: the deload tips only', () {
      final tips = _tips(
        plan(['5', '5'], rir: 3),
        history: lastTime([(100, 5), (100, 5)]),
        week: deloadWeek,
        ease: ReadinessEase.lighter,
      );
      expect(tips.easyWeek, isNotNull);
      expect(_working(tips, 0).reason, TipReason.deload);
      expect(_working(tips, 0).weight, 80);
    });
  });

  group('the rest of rule 4a', () {
    test('a history increase is held on a hold day', () {
      final tips = _tips(
        plan(['8-10'], rir: 2),
        history: lastTime([(80, 10)]),
        ease: ReadinessEase.hold,
      );
      expect(_working(tips, 0).weight, 80);
      expect(_working(tips, 0).reason, TipReason.readinessHold);
    });

    test('a history decrease stays as it is, on either level', () {
      for (final ease in [ReadinessEase.hold, ReadinessEase.lighter]) {
        final tips = _tips(
          plan(['8-10'], rir: null),
          history: lastTime([(80, 6)]),
          ease: ease,
        );
        expect(_working(tips, 0).reason, TipReason.historyDecrease);
        expect(_working(tips, 0).weight, 77.5);
      }
    });

    test('weights never drop on a hold day', () {
      final tips = _tips(
        plan(['8-10'], rir: null),
        history: lastTime([(80, 9)]),
        ease: ReadinessEase.hold,
      );
      expect(_working(tips, 0).weight, 80);
    });

    test('lighter: a rule\'s one more rep is last time\'s reps', () {
      final tips = _tips(
        plan(['8-10', '8-10', '8-10'], rir: 2),
        history: lastTime([(80, 9), (80, 9), (80, 8)]),
        rule: ProgressionRule.doubleProgression,
        ease: ReadinessEase.lighter,
      );
      final tip = _working(tips, 0);
      expect(tip.weight, 80);
      expect((tip.repsMin, tip.repsMax), (8, 8));
    });

    test('lighter: a rule\'s reset is as the rule says', () {
      final tips = _tips(
        plan(['5', '5'], rir: null),
        history: ExerciseHistory(
          sessions: [
            for (final days in [9, 6, 3])
              session(days, [
                logged(0, 100, 3, daysAgo: days),
                logged(1, 100, 3, daysAgo: days),
              ]),
          ],
        ),
        rule: ProgressionRule.linear,
        ease: ReadinessEase.lighter,
      );
      expect(_working(tips, 0).rule!.outcome, RuleOutcome.reset);
      expect(_working(tips, 0).weight, 90);
    });

    test('bodyweight exercises hold their reps', () {
      final tips = _tips(
        plan(['8-12'], rir: 2),
        history: ExerciseHistory(
          sessions: [
            session(3, [logged(0, 0, 10, daysAgo: 3)]),
          ],
        ),
        isBodyweight: true,
        ease: ReadinessEase.hold,
      );
      final tip = _working(tips, 0);
      expect((tip.repsMin, tip.repsMax), (10, 10));
      expect(tip.reason, TipReason.readinessHold);
    });

    test('after a break the increase is held already: the break says so, '
        'lighter adds its 95 %', () {
      final history = lastTime([(100, 8)], daysAgo: 20);
      final hold = _tips(
        plan(['8'], rir: null),
        history: history,
        ease: ReadinessEase.hold,
      );
      expect(hold.breakDays, isNotNull);
      expect(_working(hold, 0).reason, TipReason.afterBreak);
      final lighter = _tips(
        plan(['8'], rir: null),
        history: history,
        ease: ReadinessEase.lighter,
      );
      expect(_working(lighter, 0).weight, 95);
      expect(_working(lighter, 0).reason, TipReason.readinessLighter);
    });

    test('warm-ups count from the held weight', () {
      final tips = _tips(
        plan(['5', '5', '5'], warmups: 2, rir: 2),
        history: lastTime([(100, 5), (100, 5), (100, 5)]),
        rule: ProgressionRule.linear,
        ease: ReadinessEase.hold,
      );
      // 50 and 70 % of 100, not of 102.5.
      expect(tips.of(SetType.warmup, 0)!.weight, 50);
      expect(tips.of(SetType.warmup, 1)!.weight, 70);
    });

    test('warm-ups count from the eased weight', () {
      final tips = _tips(
        plan(['8', '8'], warmups: 1, rir: null),
        history: lastTime([(100, 8), (100, 8)]),
        ease: ReadinessEase.lighter,
      );
      // 60 % of 95.
      expect(tips.of(SetType.warmup, 0)!.weight, 57.5);
    });

    test('a timed exercise holds its time', () {
      final tips = _tips(
        [const PlannedSet(), const PlannedSet()],
        history: ExerciseHistory(
          sessions: [
            session(3, [
              logged(0, 30, null, daysAgo: 3),
              logged(1, 30, null, daysAgo: 3),
            ]),
          ],
        ),
        rule: ProgressionRule.time,
        ease: ReadinessEase.hold,
      );
      expect(_working(tips, 0).rule!.outcome, RuleOutcome.timeUp);
      expect(_working(tips, 0).seconds, 30);
      expect(_working(tips, 0).reason, TipReason.readinessHold);
    });
  });

  group('the eased weight', () {
    test('is the grid weight nearest 95 %, never under 90 %', () {
      expect(easedWeight(kgGrid, 100), 95);
      expect(easedWeight(kgGrid, 60), 57.5);
      expect(easedWeight(kgGrid, 20), 20);
      expect(easedWeight(kgGrid, 5), 5);
    });
  });
}
