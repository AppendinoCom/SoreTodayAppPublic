import 'progression_rule.dart';
import 'rule_sessions.dart';

/// What a reset leaves of the weight or the time: 10 % comes off.
const resetShare = 0.9;

/// The missed sessions in a row after which [rule] resets. Greyskull's open
/// last set makes a miss a clear sign, so it does not wait for more; 0 for
/// no rule, which never resets.
int missLimitOf(ProgressionRule rule) => switch (rule) {
  ProgressionRule.none => 0,
  ProgressionRule.greyskull => 1,
  ProgressionRule.linear ||
  ProgressionRule.doubleProgression ||
  ProgressionRule.time => 3,
};

/// The missed sessions in a row once a session came out as [result], with
/// [run] of them before it.
///
/// A run that got to [limit] was answered with a reset, and the session
/// after it starts a new one.
int missRunAfter(int run, SessionResult result, {required int limit}) {
  final before = run >= limit ? 0 : run;
  return switch (result) {
    SessionResult.hit => 0,
    SessionResult.miss => before + 1,
    SessionResult.incomplete => before,
  };
}
