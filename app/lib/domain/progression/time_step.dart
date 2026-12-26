import 'dart:math' as math;

import 'package:collection/collection.dart';

import '../model/planned_set.dart';
import '../model/workout.dart';
import 'miss_run.dart';
import 'progression_rule.dart';
import 'rule_sessions.dart';
import 'rule_step.dart';

/// How much longer a hold gets, and what times are rounded to.
const timeStepSeconds = 5;

/// What [ProgressionRule.time] asks for after [sessions] (oldest first, at
/// least one) of an exercise logged by time.
///
/// The target is not stored anywhere: it is found by going through the
/// sessions from the start. It begins at the plan's time or, where the plan
/// names none, at the shortest hold of the first session; `null` when that
/// says nothing either. A session is never held to less than the plan, so a
/// plan made harder counts at once.
RuleStep? timeStep(List<PlannedSet> working, List<RuleSession> sessions) {
  final planned = targetsOf(working, (time) => time.min)?.first;
  var next = planned ?? _shortestHold(sessions.first, working.length);
  if (next <= 0) return null;

  final limit = missLimitOf(ProgressionRule.time);
  var asked = next;
  var misses = 0;
  var outcome = RuleOutcome.timeHold;
  for (final session in sessions) {
    asked = math.max(next, planned ?? 0);
    final result = session.judge(
      working.length,
      (_, set) => _secondsOf(set) >= asked,
    );
    misses = missRunAfter(misses, result, limit: limit);
    (outcome, next) = switch (result) {
      SessionResult.hit => (RuleOutcome.timeUp, asked + timeStepSeconds),
      SessionResult.miss when misses == limit => (
        RuleOutcome.timeReset,
        _shortened(asked),
      ),
      _ => (RuleOutcome.timeHold, asked),
    };
  }
  return RuleStep(
    rule: ProgressionRule.time,
    outcome: outcome,
    seconds: next,
    baseSeconds: asked,
    misses: misses,
    missLimit: limit,
  );
}

/// How long [set] was held. The workout screen logs a timed exercise in the
/// field of the weight, other sources in the one of the seconds.
num _secondsOf(LoggedSet set) => set.seconds ?? set.weight ?? 0;

/// In whole seconds, a part of one dropped: the session the target comes
/// from has to reach it itself.
int _shortestHold(RuleSession session, int count) =>
    session.done(count).map(_secondsOf).minOrNull?.floor() ?? 0;

/// [seconds] after a reset: at least one step shorter, which the rounding of
/// a short hold would lose, but never down to nothing.
int _shortened(int seconds) {
  final rounded =
      (seconds * resetShare / timeStepSeconds).round() * timeStepSeconds;
  return math.max(
    timeStepSeconds,
    math.min(rounded, seconds - timeStepSeconds),
  );
}
