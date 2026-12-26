import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/previous_performance.dart';
import 'package:soretoday/domain/model/week_kind.dart';
import 'package:soretoday/domain/progression/progression_rule.dart';
import 'package:soretoday/domain/progression/rule_sessions.dart';
import 'package:soretoday/domain/progression/rule_step.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';

import 'progression_support.dart';

/// [session] as done in a week of [kind].
PreviousPerformance inWeek(WeekKind kind, PreviousPerformance session) =>
    PreviousPerformance(
      at: session.at,
      sets: session.sets,
      position: session.position,
      weekKind: kind,
    );

PreviousPerformance deload(PreviousPerformance session) =>
    inWeek(WeekKind.deload, session);

PreviousPerformance intro(PreviousPerformance session) =>
    inWeek(WeekKind.intro, session);

/// The same step, field by field that a lifter sees.
Matcher sameStepAs(RuleStep? expected) => predicate<RuleStep?>(
  (actual) =>
      actual?.outcome == expected?.outcome &&
      actual?.weight == expected?.weight &&
      actual?.seconds == expected?.seconds &&
      actual?.repsMin == expected?.repsMin &&
      actual?.misses == expected?.misses,
  'the same step as $expected',
);

void main() {
  group('normal → deload → normal: the deload is passed over', () {
    test('linear: two misses, a light deload, still two misses', () {
      final normal = [
        done(21, [(100, 5), (100, 4)]),
        done(14, [(100, 5), (100, 3)]),
      ];
      // The deload's sets fall short of the plan's reps, at a lighter
      // weight, and carry no logged RIR: neither a miss nor a reset.
      final week = deload(done(7, [(80, 3), (80, 3)]));

      final withDeload = step(ProgressionRule.linear, sets(2, '5'), [
        ...normal,
        week,
      ]);
      final without = step(ProgressionRule.linear, sets(2, '5'), normal);

      expect(withDeload, sameStepAs(without));
      expect(withDeload!.outcome, isNot(RuleOutcome.reset));
      expect(withDeload.misses, 2);
      expect(withDeload.weight, 100);
    });

    test('linear: a hit before the deload still earns its step', () {
      final next = step(ProgressionRule.linear, sets(2, '5'), [
        done(14, [(100, 5), (100, 5)]),
        deload(done(7, [(70, 5), (70, 5)])),
      ])!;

      expect(next.outcome, RuleOutcome.up);
      expect(next.weight, 102.5);
    });

    test('double progression climbs on from the last normal week', () {
      final normal = [
        done(14, [(60, 10), (60, 9)]),
      ];
      final next = step(ProgressionRule.doubleProgression, sets(2, '8-12'), [
        ...normal,
        deload(done(7, [(45, 8), (45, 8)])),
      ]);

      expect(
        next,
        sameStepAs(
          step(ProgressionRule.doubleProgression, sets(2, '8-12'), normal),
        ),
      );
      expect(next!.weight, 60);
    });

    test('greyskull takes no 10 % off for a deload', () {
      final normal = [
        done(14, [(80, 5), (80, 7)]),
      ];
      final next = step(ProgressionRule.greyskull, sets(2, '5'), [
        ...normal,
        deload(done(7, [(60, 3), (60, 3)])),
      ])!;

      expect(next.outcome, RuleOutcome.up);
      expect(
        next,
        sameStepAs(step(ProgressionRule.greyskull, sets(2, '5'), normal)),
      );
    });

    test('time goes on from the last normal hold', () {
      final normal = [
        held(14, [30, 30]),
      ];
      final next = step(ProgressionRule.time, sets(2, '30s'), [
        ...normal,
        deload(held(7, [15, 15])),
      ]);

      expect(
        next,
        sameStepAs(step(ProgressionRule.time, sets(2, '30s'), normal)),
      );
    });
  });

  group('intro → normal', () {
    test('an intro week alone gives a rule nothing to judge', () {
      for (final rule in [
        ProgressionRule.linear,
        ProgressionRule.doubleProgression,
        ProgressionRule.greyskull,
      ]) {
        expect(
          step(rule, sets(2, '5'), [
            intro(done(7, [(40, 3), (40, 3)])),
          ]),
          isNull,
          reason: rule.name,
        );
      }
      expect(
        step(ProgressionRule.time, sets(2, '30s'), [
          intro(held(7, [10, 10])),
        ]),
        isNull,
      );
    });

    test('the first normal week is judged on its own', () {
      for (final rule in [
        ProgressionRule.linear,
        ProgressionRule.doubleProgression,
        ProgressionRule.greyskull,
      ]) {
        final normal = [
          done(7, [(60, 5), (60, 5)]),
        ];
        expect(
          step(rule, sets(2, '5'), [
            intro(done(14, [(40, 3), (40, 3)])),
            ...normal,
          ]),
          sameStepAs(step(rule, sets(2, '5'), normal)),
          reason: rule.name,
        );
      }
    });
  });

  test('ruleSessions leaves out intro and deload sessions', () {
    final sessions = ruleSessions(
      ExerciseHistory(
        sessions: [
          intro(done(21, [(40, 5)])),
          done(14, [(60, 5)]),
          deload(done(7, [(45, 5)])),
        ],
      ),
    );

    expect([for (final s in sessions) s.weight], [60]);
  });
}
