import 'dart:math' as math;

import 'package:collection/collection.dart';

import '../model/planned_set.dart';
import '../model/rep_target.dart';
import '../model/workout.dart';
import '../tips/tip_history.dart';

/// Weights no further apart than this are one weight: a value typed in
/// pounds does not come back from kilograms to the last digit.
const sameWeightWithin = 0.01;

/// How a session went against what its sets aimed for.
enum SessionResult {
  /// Every planned set was done and made its target.
  hit,

  /// At least one of the sets done fell short.
  miss,

  /// Nothing fell short, but a planned set was not done. Stopping early
  /// says nothing about strength, so it is neither of the other two.
  incomplete,
}

/// One earlier session of an exercise as the progression rules see it: only
/// its working sets, each found by its place in the plan.
class RuleSession {
  RuleSession(this.at, Iterable<LoggedSet> sets, {this.isEasyWeek = false})
    : _working = {
        for (final set in sets)
          if (set.type == SetType.working) set.index: set,
      };

  final DateTime at;

  /// Meant to be easy: an intro or a deload week, or made lighter for the
  /// day's Readiness.
  final bool isEasyWeek;

  final Map<int, LoggedSet> _working;

  /// Whether the rules may judge the session. One without working sets has
  /// nothing to judge, and one that was easy on purpose is no failure.
  bool get counts =>
      _working.isNotEmpty &&
      !isEasyWeek &&
      !_working.values.every((set) => (set.rir ?? 0) >= deloadRir);

  /// The heaviest working set, in kilograms; 0 when none had a weight.
  late final double weight = _working.values.fold(
    0,
    (heaviest, set) => math.max(heaviest, (set.weight ?? 0).toDouble()),
  );

  /// The sets done of the first [count] planned ones.
  List<LoggedSet> done(int count) => [
    for (var index = 0; index < count; index++) ?_working[index],
  ];

  /// The reps of the first [count] planned sets, 0 for one not done.
  List<int> reps(int count) => [
    for (var index = 0; index < count; index++) _working[index]?.reps ?? 0,
  ];

  /// Whether each of the first [count] planned sets was done.
  bool isComplete(int count) => done(count).length == count;

  /// The result over the first [count] planned sets, where [makes] tells
  /// whether the set done for one of them was good enough.
  SessionResult judge(
    int count,
    bool Function(int index, LoggedSet set) makes,
  ) {
    for (var index = 0; index < count; index++) {
      final set = _working[index];
      if (set != null && !makes(index, set)) return SessionResult.miss;
    }
    return isComplete(count) ? SessionResult.hit : SessionResult.incomplete;
  }

  /// The result against the reps in [targets], one for each planned set. A
  /// set also has to be as heavy as the session: reps made with less weight
  /// do not earn more of it.
  SessionResult against(List<int> targets) => judge(
    targets.length,
    (index, set) =>
        (set.weight ?? 0) >= weight - sameWeightWithin &&
        (set.reps ?? 0) >= targets[index],
  );
}

/// The sessions of [history] a progression rule goes by, oldest first.
List<RuleSession> ruleSessions(ExerciseHistory history) => [
  for (final past in history.counted)
    RuleSession(past.at, past.sets, isEasyWeek: past.isEasy),
].where((session) => session.counts).sortedBy((session) => session.at);

/// The number of reps each of the [working] sets aims for, the end of its
/// range that [pick] takes. A set planned in words (`AMRAP`) aims for the
/// first number among the others; `null` when the plan has no number.
List<int>? targetsOf(
  List<PlannedSet> working,
  int? Function(RepTarget reps) pick,
) {
  final numbers = [
    for (final set in working)
      switch (set.reps) {
        final reps? => pick(reps),
        null => null,
      },
  ];
  final spare = numbers.nonNulls.firstOrNull;
  if (spare == null) return null;
  return [for (final number in numbers) number ?? spare];
}
