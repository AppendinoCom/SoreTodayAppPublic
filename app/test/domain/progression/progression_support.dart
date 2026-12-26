import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/previous_performance.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/progression/next_step.dart';
import 'package:soretoday/domain/progression/progression_rule.dart';
import 'package:soretoday/domain/progression/rule_step.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';

final now = DateTime.utc(2026, 3, 20, 18);

/// [count] working sets of [reps].
List<PlannedSet> sets(int count, String reps) => [
  for (var i = 0; i < count; i++) PlannedSet(reps: RepTarget.parse(reps)),
];

/// A session [daysAgo] days back with working sets as (weight, reps); a
/// `null` weight is a set without one.
PreviousPerformance done(int daysAgo, List<(num?, int)> working, {num? rir}) =>
    PreviousPerformance(
      at: now.subtract(Duration(days: daysAgo)),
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
    );

/// A session of a timed exercise: the seconds held go where the weight is.
PreviousPerformance held(int daysAgo, List<int> seconds) => PreviousPerformance(
  at: now.subtract(Duration(days: daysAgo)),
  sets: [
    for (final (index, held) in seconds.indexed)
      LoggedSet(
        type: SetType.working,
        index: index,
        loggedAt: now.subtract(Duration(days: daysAgo)),
        weight: held,
      ),
  ],
);

RuleStep? step(
  ProgressionRule rule,
  List<PlannedSet> working,
  List<PreviousPerformance> sessions, {
  WeightUnit unit = WeightUnit.kg,
}) => nextRuleStep(
  rule: rule,
  working: working,
  history: ExerciseHistory(sessions: sessions),
  grid: WeightGrid(unit),
);
