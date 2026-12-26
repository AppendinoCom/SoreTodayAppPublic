import 'package:collection/collection.dart';

import '../model/planned_set.dart';
import '../tips/tip_history.dart';
import '../tips/weight_grid.dart';
import 'miss_run.dart';
import 'progression_rule.dart';
import 'rule_sessions.dart';
import 'rule_step.dart';
import 'time_step.dart';

export 'miss_run.dart' show missLimitOf, resetShare;
export 'time_step.dart' show timeStepSeconds;

/// The reps in Greyskull's last set that earn a double step.
const greyskullDoubleAt = 10;

/// What [rule] asks for in the next session of an exercise planned as the
/// [working] sets, after everything in its [history].
///
/// Nothing about a rule is stored: the misses in a row, and the target of
/// an exercise without a weight or by time, come from going through the
/// sessions from the oldest one.
///
/// `null` when the rule has nothing to say: no rule, no working set, no
/// session that counts, or a plan without the numbers the rule needs.
RuleStep? nextRuleStep({
  required ProgressionRule rule,
  required List<PlannedSet> working,
  required ExerciseHistory history,
  required WeightGrid grid,
}) {
  if (rule == ProgressionRule.none || working.isEmpty) return null;
  final sessions = ruleSessions(history);
  if (sessions.isEmpty) return null;
  if (rule == ProgressionRule.time) return timeStep(working, sessions);
  if (sessions.last.weight <= 0) return _repsStep(rule, working, sessions);
  return rule == ProgressionRule.doubleProgression
      ? _rangeStep(working, sessions, grid)
      : _weightStep(rule, working, sessions, grid);
}

/// Linear and Greyskull: weight after every session that made its reps.
RuleStep? _weightStep(
  ProgressionRule rule,
  List<PlannedSet> working,
  List<RuleSession> sessions,
  WeightGrid grid,
) {
  final targets = targetsOf(working, (reps) => reps.min);
  if (targets == null) return null;

  final limit = missLimitOf(rule);
  var misses = 0;
  var result = SessionResult.incomplete;
  for (final session in sessions) {
    result = session.against(targets);
    misses = missRunAfter(misses, result, limit: limit);
  }
  final last = sessions.last;
  final openReps = last.reps(targets.length).last;
  final isDouble =
      rule == ProgressionRule.greyskull && openReps >= greyskullDoubleAt;
  final outcome = switch (result) {
    SessionResult.hit => isDouble ? RuleOutcome.doubleUp : RuleOutcome.up,
    SessionResult.miss when misses == limit => RuleOutcome.reset,
    _ => RuleOutcome.hold,
  };
  return RuleStep(
    rule: rule,
    outcome: outcome,
    weight: _weightAfter(outcome, last.weight, grid),
    baseWeight: last.weight,
    reached: outcome == RuleOutcome.doubleUp ? openReps : targets.min,
    misses: misses,
    missLimit: limit,
  );
}

/// Double progression: reps up to the top of the range, then weight. Its
/// misses are stalls, sessions that brought no rep more at the same weight.
RuleStep? _rangeStep(
  List<PlannedSet> working,
  List<RuleSession> sessions,
  WeightGrid grid,
) {
  final bottoms = targetsOf(working, (reps) => reps.min);
  final tops = targetsOf(working, (reps) => reps.max);
  if (bottoms == null || tops == null) return null;

  const rule = ProgressionRule.doubleProgression;
  final count = working.length;
  final limit = missLimitOf(rule);
  var stalls = 0;
  var isAtTop = false;
  RuleSession? before;
  for (final session in sessions) {
    isAtTop = session.against(tops) == SessionResult.hit;
    final result = !session.isComplete(count)
        ? SessionResult.incomplete
        : !isAtTop && before != null && _isStall(before, session, count)
        ? SessionResult.miss
        : SessionResult.hit;
    stalls = missRunAfter(stalls, result, limit: limit);
    // A session cut short has fewer reps for another reason than strength:
    // the next one is compared with the last full one.
    if (result != SessionResult.incomplete) before = session;
  }
  final last = sessions.last;
  final outcome = isAtTop
      ? RuleOutcome.up
      : stalls == limit
      ? RuleOutcome.reset
      : RuleOutcome.climb;
  final aim = outcome == RuleOutcome.climb
      ? (_fewestReps(last, count) + 1).clamp(bottoms.first, tops.first)
      : bottoms.first;
  return RuleStep(
    rule: rule,
    outcome: outcome,
    weight: _weightAfter(outcome, last.weight, grid),
    baseWeight: last.weight,
    repsMin: aim,
    repsMax: aim,
    reached: tops.min,
    misses: stalls,
    missLimit: limit,
  );
}

/// The same weight as [before] and no more reps over the [count] planned
/// sets together.
bool _isStall(RuleSession before, RuleSession session, int count) =>
    (session.weight - before.weight).abs() <= sameWeightWithin &&
    session.reps(count).sum <= before.reps(count).sum;

/// Any of the weight rules on an exercise done without one: there is
/// nothing to load, so it goes up by a rep at a time and never resets.
///
/// The target starts at the plan's reps or, where the plan has no number,
/// at the weakest set of the first session.
RuleStep _repsStep(
  ProgressionRule rule,
  List<PlannedSet> working,
  List<RuleSession> sessions,
) {
  final count = working.length;
  var target =
      targetsOf(working, (reps) => reps.min)?.first ??
      _fewestReps(sessions.first, count);
  // The target last made; the first one until then.
  var reached = target;
  var outcome = RuleOutcome.repsHold;
  for (final session in sessions) {
    final result = session.judge(count, (_, set) => (set.reps ?? 0) >= target);
    if (result == SessionResult.hit) {
      outcome = RuleOutcome.repsUp;
      reached = target;
      target++;
    } else {
      outcome = RuleOutcome.repsHold;
    }
  }
  return RuleStep(
    rule: rule,
    outcome: outcome,
    repsMin: target,
    repsMax: target,
    reached: reached,
  );
}

/// The reps of the weakest of the [count] planned sets that was done; 0
/// when none was.
int _fewestReps(RuleSession session, int count) =>
    session.done(count).map((set) => set.reps ?? 0).minOrNull ?? 0;

double _weightAfter(RuleOutcome outcome, double weight, WeightGrid grid) =>
    switch (outcome) {
      RuleOutcome.up => _heavier(weight, grid, steps: 1),
      RuleOutcome.doubleUp => _heavier(weight, grid, steps: 2),
      RuleOutcome.reset => _lighter(weight, grid),
      _ => weight,
    };

/// [steps] steps over [weight], and in any case a heavier weight: where the
/// gym's weights lie further apart than a step, the next one it has.
double _heavier(double weight, WeightGrid grid, {required int steps}) {
  final next = grid.nearest(weight + steps * grid.step);
  return next > weight + sameWeightWithin ? next : grid.above(weight);
}

/// [weight] after a reset. Ten per cent of a light weight rounds back to
/// itself, then it is the next lighter one; the lightest there is stays.
double _lighter(double weight, WeightGrid grid) {
  final next = grid.nearest(weight * resetShare);
  return next < weight - sameWeightWithin ? next : grid.below(weight) ?? weight;
}
