import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/progression/next_step.dart';
import 'package:soretoday/domain/progression/progression_rule.dart';
import 'package:soretoday/domain/progression/rule_sessions.dart';
import 'package:soretoday/domain/progression/rule_step.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

import 'progression_support.dart';

/// A workout of the bench press [daysAgo] days back with working sets as
/// (weight, reps), marked with [ease] for the day's Readiness.
Workout _workout(
  int daysAgo,
  List<(num, int)> working, {
  ReadinessEase ease = ReadinessEase.none,
  num? rir,
}) => Workout(
  id: 'w$daysAgo',
  startedAt: now.subtract(Duration(days: daysAgo)),
  readiness: ease == ReadinessEase.none ? null : WorkoutReadiness(level: ease),
  exercises: [
    WorkoutExercise(
      exerciseId: 'bench',
      sets: [
        for (final (index, (weight, reps)) in working.indexed)
          LoggedSet(
            type: SetType.working,
            index: index,
            loggedAt: now.subtract(Duration(days: daysAgo)),
            weight: weight,
            reps: reps,
            rir: rir,
          ),
      ],
    ),
  ],
);

ExerciseHistory _history(List<Workout> workouts) =>
    TrainingHistory(workouts: workouts).of('bench');

RuleStep? _linear(List<Workout> workouts) => nextRuleStep(
  rule: ProgressionRule.linear,
  working: sets(3, '5'),
  history: _history(workouts),
  grid: const WeightGrid(WeightUnit.kg),
);

/// Progression after a Readiness day (docs/wellness/READINESS_PLAN.md
/// §11.4.3, the two rows of §11.4.4).
void main() {
  test('progression skips a lighter session', () {
    final step = _linear([
      _workout(6, [(100, 5), (100, 5), (100, 5)]),
      _workout(3, [(100, 4), (100, 4)], ease: ReadinessEase.lighter, rir: 3),
    ]);
    expect(step!.outcome, RuleOutcome.up);
    expect(step.weight, 102.5);
    expect(step.misses, 0);
  });

  test('progression counts a held session', () {
    final step = _linear([
      _workout(6, [(100, 5), (100, 5), (100, 5)]),
      _workout(3, [(100, 5), (100, 5), (100, 4)], ease: ReadinessEase.hold),
    ]);
    expect(step!.outcome, RuleOutcome.hold);
    expect(step.weight, 100);
    expect(step.misses, 1);
    expect(step.missLimit, 3);
  });

  test('a Go-lighter session is not a miss: three in a row do not reset '
      'the weight', () {
    final lighter = [(100, 4), (100, 4)];
    final step = _linear([
      _workout(12, [(100, 5), (100, 5), (100, 5)]),
      _workout(9, lighter, ease: ReadinessEase.lighter, rir: 3),
      _workout(6, lighter, ease: ReadinessEase.lighter, rir: 3),
      _workout(3, lighter, ease: ReadinessEase.lighter, rir: 3),
    ]);
    expect(step!.outcome, isNot(RuleOutcome.reset));
    expect(step.outcome, RuleOutcome.up);
    expect(step.weight, 102.5);
  });

  test('a lighter session is left out of what the rules judge', () {
    final sessions = ruleSessions(
      _history([
        _workout(6, [(100, 5)]),
        _workout(3, [(100, 4)], ease: ReadinessEase.lighter),
      ]),
    );
    expect(sessions, hasLength(1));
  });

  group('"last time" of the history tips', () {
    test('skips a lighter session', () {
      final history = _history([
        _workout(6, [(100, 8)]),
        _workout(3, [(105, 8)], ease: ReadinessEase.lighter),
      ]);
      expect(history.best(SetType.working, 0)!.weight, 100);
    });

    test('counts a held session', () {
      final history = _history([
        _workout(6, [(100, 8)]),
        _workout(3, [(105, 8)], ease: ReadinessEase.hold),
      ]);
      expect(history.best(SetType.working, 0)!.weight, 105);
    });

    test('falls back on a lighter session when there is nothing else', () {
      final history = _history([
        _workout(3, [(95, 8)], ease: ReadinessEase.lighter),
      ]);
      expect(history.best(SetType.working, 0)!.weight, 95);
    });
  });
}
