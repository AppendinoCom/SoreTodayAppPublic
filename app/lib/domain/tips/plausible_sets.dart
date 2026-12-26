import '../model/planned_set.dart';
import '../model/previous_performance.dart';
import '../model/workout.dart';

/// More reps than this on a set with a weight is no real set: a typo or a
/// test entry (`999 kg × 999`).
const maxWeightedReps = 100;

/// A set more than this many times the median of the lifter's sets of the
/// same kind (its weight, or its reps) stands apart from everything else
/// they logged of the exercise.
const outlierFactor = 3;

/// Reps up to this many never count as too many against the median: a
/// burnout set of 25 after sets of 8 is real.
const plainRepsLimit = 30;

/// How many other sets of the same kind it takes before a median judges a
/// set; with fewer the lifter's normal is not known yet.
const minPeers = 3;

/// [sessions] without the sets no lifter could have done: a weighted set
/// of more than [maxWeightedReps] reps, or a set far apart (more than
/// [outlierFactor] times) from the median weight or reps of the
/// exercise's other sets of the same kind (warm-up, working set, drop
/// set…), once [minPeers] others are known. Reps within [plainRepsLimit]
/// always count.
///
/// The guard only keeps such a set from driving a suggestion or a
/// placeholder; the stored training is left as it is. Sessions that lose
/// nothing are returned unchanged.
List<PreviousPerformance> withoutOutliers(List<PreviousPerformance> sessions) {
  final normal = _NormalSets.of(sessions);
  var changed = false;
  final checked = <PreviousPerformance>[];
  for (final session in sessions) {
    final kept = [
      for (final set in session.sets)
        if (normal.isPlausible(set)) set,
    ];
    if (kept.length == session.sets.length) {
      checked.add(session);
      continue;
    }
    changed = true;
    checked.add(
      PreviousPerformance(
        at: session.at,
        position: session.position,
        sets: kept,
        weekKind: session.weekKind,
        madeLighter: session.madeLighter,
      ),
    );
  }
  return changed ? checked : sessions;
}

/// The median weight and reps of each kind of set, over every set of it.
class _NormalSets {
  _NormalSets(this._weights, this._reps);

  factory _NormalSets.of(List<PreviousPerformance> sessions) {
    final weights = <SetType, List<num>>{};
    final reps = <SetType, List<num>>{};
    for (final session in sessions) {
      for (final set in session.sets) {
        final weight = set.weight ?? 0;
        if (weight > 0) weights.putIfAbsent(set.type, () => []).add(weight);
        final count = set.reps ?? 0;
        if (count > 0) reps.putIfAbsent(set.type, () => []).add(count);
      }
    }
    return _NormalSets(
      {for (final entry in weights.entries) entry.key: _median(entry.value)},
      {for (final entry in reps.entries) entry.key: _median(entry.value)},
    );
  }

  /// Median by kind; `null` where too few sets are known to judge by.
  final Map<SetType, num?> _weights;
  final Map<SetType, num?> _reps;

  bool isPlausible(LoggedSet set) {
    final weight = set.weight ?? 0;
    final reps = set.reps ?? 0;
    if (weight > 0 && reps > maxWeightedReps) return false;
    final normalWeight = _weights[set.type];
    if (weight > 0 &&
        normalWeight != null &&
        weight > normalWeight * outlierFactor) {
      return false;
    }
    final normalReps = _reps[set.type];
    return reps <= plainRepsLimit ||
        normalReps == null ||
        reps <= normalReps * outlierFactor;
  }
}

/// The median of [values] (the set judged is one of them), or `null` when
/// fewer than [minPeers] others stand beside it.
num? _median(List<num> values) {
  if (values.length <= minPeers) return null;
  final sorted = [...values]..sort();
  final middle = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[middle]
      : (sorted[middle - 1] + sorted[middle]) / 2;
}
