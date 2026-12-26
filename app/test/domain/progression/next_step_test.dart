import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/progression/next_step.dart';
import 'package:soretoday/domain/progression/progression_rule.dart';
import 'package:soretoday/domain/progression/rule_step.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';

import 'progression_support.dart';

const _linear = ProgressionRule.linear;
const _double = ProgressionRule.doubleProgression;
const _greyskull = ProgressionRule.greyskull;

void main() {
  group('nothing to say', () {
    test('no rule, no history, or a plan without numbers', () {
      final last = [
        done(3, [(60, 8), (60, 8)]),
      ];
      expect(step(ProgressionRule.none, sets(2, '8'), last), isNull);
      expect(step(_linear, sets(2, '8'), const []), isNull);
      expect(step(_linear, sets(2, 'AMRAP'), last), isNull);
    });
  });

  group('linear', () {
    test('every set at its target: one step heavier', () {
      final next = step(_linear, sets(3, '8-10'), [
        done(3, [(60, 8), (60, 9), (60, 8)]),
      ])!;

      expect(next.outcome, RuleOutcome.up);
      expect(next.weight, 62.5);
      expect(next.change, 2.5);
      expect(next.reached, 8);
      expect(next.repsMin, isNull, reason: 'the plan keeps its reps');
    });

    test('a set short or a lighter set is a miss', () {
      final short = step(_linear, sets(3, '8'), [
        done(3, [(60, 8), (60, 7), (60, 8)]),
      ])!;
      final lighter = step(_linear, sets(3, '8'), [
        done(3, [(60, 8), (60, 8), (50, 8)]),
      ])!;

      for (final next in [short, lighter]) {
        expect(next.outcome, RuleOutcome.hold);
        expect(next.weight, 60);
        expect((next.misses, next.missLimit), (1, 3));
      }
    });

    test('three misses in a row: 10 % lighter, then the count starts over', () {
      final miss = [(100, 5), (100, 4)];
      final reset = step(_linear, sets(2, '5'), [
        done(9, miss),
        done(6, miss),
        done(3, miss),
      ])!;
      expect(reset.outcome, RuleOutcome.reset);
      expect(reset.weight, 90);
      expect(reset.misses, 3);

      final after = step(_linear, sets(2, '5'), [
        done(12, miss),
        done(9, miss),
        done(6, miss),
        done(3, [(90, 5), (90, 4)]),
      ])!;
      expect(after.outcome, RuleOutcome.hold);
      expect(after.misses, 1);
    });

    test('a hit in between starts the count of misses again', () {
      final next = step(_linear, sets(1, '5'), [
        done(9, [(100, 4)]),
        done(6, [(100, 5)]),
        done(3, [(102.5, 4)]),
      ])!;

      expect(next.outcome, RuleOutcome.hold);
      expect(next.misses, 1);
    });

    test('a reset of a light weight takes at least one step', () {
      final next = step(_linear, sets(1, '8'), [
        done(9, [(10, 6)]),
        done(6, [(10, 6)]),
        done(3, [(10, 6)]),
      ])!;

      expect(next.weight, 7.5);
    });

    test('pounds: steps of 5 lb', () {
      final lb135 = WeightUnit.lb.toKg(135);
      final up = step(_linear, sets(1, '5'), [
        done(3, [(lb135, 5)]),
      ], unit: WeightUnit.lb)!;
      expect(WeightUnit.lb.fromKg(up.weight!), 140);

      final misses = [
        for (final days in [9, 6, 3]) done(days, [(lb135, 3)]),
      ];
      final reset = step(_linear, sets(1, '5'), misses, unit: WeightUnit.lb)!;
      expect(WeightUnit.lb.fromKg(reset.weight!), 120);
    });

    test('deload sessions do not count', () {
      final next = step(_linear, sets(1, '5'), [
        done(6, [(100, 5)]),
        done(3, [(70, 3)], rir: 4),
      ])!;

      expect(next.outcome, RuleOutcome.up);
      expect(next.weight, 102.5);
    });

    test('sessions before "use as new reference" do not count', () {
      final miss = [(100, 3)];
      final next = nextRuleStep(
        rule: _linear,
        working: sets(1, '5'),
        history: ExerciseHistory(
          sessions: [done(9, miss), done(6, miss), done(3, miss)],
          resetAt: now.subtract(const Duration(days: 4)),
        ),
        grid: const WeightGrid(WeightUnit.kg),
      )!;

      expect(next.outcome, RuleOutcome.hold);
      expect(next.misses, 2);
    });
  });

  group('Greyskull LP', () {
    test('targets reached: one step; the last set at 10+: two', () {
      final one = step(_greyskull, sets(3, '5'), [
        done(3, [(60, 5), (60, 5), (60, 8)]),
      ])!;
      expect(one.outcome, RuleOutcome.up);
      expect(one.weight, 62.5);

      final two = step(_greyskull, sets(3, '5'), [
        done(3, [(60, 5), (60, 5), (60, 10)]),
      ])!;
      expect(two.outcome, RuleOutcome.doubleUp);
      expect(two.weight, 65);
      expect(two.reached, 10);
    });

    test('one miss resets by 10 %', () {
      final next = step(_greyskull, sets(3, '5'), [
        done(3, [(100, 5), (100, 5), (100, 4)]),
      ])!;

      expect(next.outcome, RuleOutcome.reset);
      expect(next.weight, 90);
      expect((next.misses, next.missLimit), (1, 1));
    });

    test('a last set planned as words takes the others\' target', () {
      final plan = [...sets(2, '5'), ...sets(1, 'AMRAP')];
      final next = step(_greyskull, plan, [
        done(3, [(60, 5), (60, 5), (60, 4)]),
      ])!;

      expect(next.outcome, RuleOutcome.reset);
    });
  });

  group('double progression', () {
    test('inside the range: same weight, one rep over the weakest set', () {
      final next = step(_double, sets(3, '8-12'), [
        done(3, [(40, 10), (40, 9), (40, 9)]),
      ])!;

      expect(next.outcome, RuleOutcome.climb);
      expect(next.weight, 40);
      expect((next.repsMin, next.repsMax), (10, 10));
    });

    test('top of the range in every set: heavier and back to the bottom', () {
      final next = step(_double, sets(3, '8-12'), [
        done(3, [(40, 12), (40, 12), (40, 13)]),
      ])!;

      expect(next.outcome, RuleOutcome.up);
      expect(next.weight, 42.5);
      expect((next.repsMin, next.repsMax), (8, 8));
      expect(next.reached, 12);
    });

    test('under the range aims for the bottom', () {
      final next = step(_double, sets(2, '8-12'), [
        done(3, [(40, 6), (40, 5)]),
      ])!;

      expect(next.repsMin, 8);
    });

    test('three sessions without more reps at one weight: reset', () {
      final stuck = [(40, 9), (40, 9)];
      final next = step(_double, sets(2, '8-12'), [
        done(12, stuck),
        done(9, stuck),
        done(6, stuck),
        done(3, stuck),
      ])!;

      expect(next.outcome, RuleOutcome.reset);
      expect(next.weight, 35);
      expect(next.repsMin, 8);
    });

    test('more reps than last time is progress, not a stall', () {
      final next = step(_double, sets(2, '8-12'), [
        done(12, [(40, 9), (40, 9)]),
        done(9, [(40, 9), (40, 9)]),
        done(6, [(40, 9), (40, 9)]),
        done(3, [(40, 10), (40, 9)]),
      ])!;

      expect(next.outcome, RuleOutcome.climb);
      expect(next.misses, 0);
    });
  });

  group('without a weight', () {
    test('every set at its target: one rep more; otherwise the same', () {
      final up = step(_linear, sets(3, '10'), [
        done(3, [(null, 10), (null, 11), (0, 10)]),
      ])!;
      expect(up.outcome, RuleOutcome.repsUp);
      expect(up.weight, isNull);
      expect((up.repsMin, up.reached), (11, 10));

      final twice = step(_linear, sets(3, '10'), [
        done(6, [(null, 10), (null, 10), (null, 10)]),
        done(3, [(null, 11), (null, 11), (null, 10)]),
      ])!;
      expect(twice.outcome, RuleOutcome.repsHold);
      expect(twice.repsMin, 11);
    });
  });

  group('add time', () {
    const rule = ProgressionRule.time;

    test('every set held for the plan\'s time: five seconds longer', () {
      final next = step(rule, sets(3, '30'), [
        held(3, [30, 32, 30]),
      ])!;

      expect(next.outcome, RuleOutcome.timeUp);
      expect((next.seconds, next.baseSeconds), (35, 30));
      expect(next.secondsChange, 5);
    });

    test('the raised time is the target of the next session', () {
      final next = step(rule, sets(2, '30'), [
        held(6, [30, 30]),
        held(3, [35, 33]),
      ])!;

      expect(next.outcome, RuleOutcome.timeHold);
      expect(next.seconds, 35);
      expect(next.misses, 1);
    });

    test('three short sessions: 10 % shorter, in steps of five', () {
      final short = [40, 30];
      final next = step(rule, sets(2, '40'), [
        held(9, short),
        held(6, short),
        held(3, short),
      ])!;

      expect(next.outcome, RuleOutcome.timeReset);
      expect(next.seconds, 35);
    });

    test('without a planned time the first session sets it', () {
      final next = step(rule, sets(2, ''), [
        held(3, [20, 25]),
      ])!;

      expect(next.seconds, 25);
    });
  });
}
