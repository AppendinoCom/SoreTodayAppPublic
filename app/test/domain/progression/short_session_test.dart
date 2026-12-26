import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/progression/progression_rule.dart';
import 'package:soretoday/domain/progression/rule_step.dart';

import 'progression_support.dart';

/// An exercise completed early is a real session with fewer sets: a set
/// not done is not a set failed with zero reps.
void main() {
  const linear = ProgressionRule.linear;

  group('linear', () {
    test('fewer sets, every one at its target: same weight, no miss', () {
      final next = step(linear, sets(3, '8'), [
        done(3, [(60, 8), (60, 8)]),
      ])!;
      expect(next.outcome, RuleOutcome.hold);
      expect(next.weight, 60);
      expect(next.misses, 0);
    });

    test('fewer sets with one short of its target: a miss', () {
      final next = step(linear, sets(3, '8'), [
        done(3, [(60, 8), (60, 6)]),
      ])!;
      expect(next.outcome, RuleOutcome.hold);
      expect(next.misses, 1);
    });

    test('short sessions do not add up to a reset', () {
      final short = [(100, 5), (100, 5)];
      final next = step(linear, sets(3, '5'), [
        done(9, short),
        done(6, short),
        done(3, short),
      ])!;
      expect(next.outcome, RuleOutcome.hold);
      expect(next.weight, 100);
    });

    test('a short session between misses neither counts nor clears', () {
      final miss = [(100, 5), (100, 4), (100, 4)];
      final next = step(linear, sets(3, '5'), [
        done(9, miss),
        done(6, [(100, 5)]),
        done(3, miss),
      ])!;
      expect(next.misses, 2);
    });
  });

  group('double progression', () {
    const rule = ProgressionRule.doubleProgression;

    test('aims over the weakest set done, not over a missing one', () {
      final next = step(rule, sets(3, '8-12'), [
        done(3, [(60, 10), (60, 10)]),
      ])!;
      expect(next.outcome, RuleOutcome.climb);
      expect((next.repsMin, next.repsMax), (11, 11));
      expect(next.weight, 60);
    });

    test('short sessions are not a stall', () {
      final full = [(60, 10), (60, 10), (60, 10)];
      final short = [(60, 10)];
      final next = step(rule, sets(3, '8-12'), [
        done(12, full),
        done(9, short),
        done(6, short),
        done(3, short),
      ])!;
      expect(next.outcome, RuleOutcome.climb);
      expect(next.weight, 60);
    });
  });

  test('without a weight: a short session earns no rep more', () {
    final next = step(linear, sets(3, '10'), [
      done(3, [(null, 12), (null, 12)]),
    ])!;
    expect(next.outcome, RuleOutcome.repsHold);
    expect(next.repsMin, 10);
  });

  test('without a weight or a number: the target comes from sets done', () {
    // Before, the missing sets counted as 0 reps and the target became 0.
    final next = step(linear, sets(3, 'AMRAP'), [
      done(3, [(null, 12)]),
    ])!;
    expect(next.outcome, RuleOutcome.repsHold);
    expect(next.repsMin, 12);
  });

  group('time', () {
    const rule = ProgressionRule.time;

    test('fewer holds, each held: the same time, no miss', () {
      final next = step(rule, sets(3, '30'), [
        held(3, [30, 30]),
      ])!;
      expect(next.outcome, RuleOutcome.timeHold);
      expect(next.seconds, 30);
      expect(next.misses, 0);
    });

    test('a hold done short still counts as a miss', () {
      final next = step(rule, sets(3, '30'), [
        held(3, [30, 20]),
      ])!;
      expect(next.misses, 1);
    });
  });
}
