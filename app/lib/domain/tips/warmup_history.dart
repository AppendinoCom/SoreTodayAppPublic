import '../model/planned_set.dart';
import '../model/previous_performance.dart';
import '../model/workout.dart';
import 'tip_history.dart';

/// A warm-up the lifter did before at one position, and the working
/// weight they did that day.
typedef PastWarmup = ({double weight, int reps, double? working});

/// The latest warm-up at [index] the lifter logged with a weight and reps,
/// from the sessions that count (`ExerciseHistory.counted`): from a
/// normal week while there is one, else from any. `null` when none was
/// logged there: then the warm-up follows the shares of the working
/// weight.
PastWarmup? pastWarmup(ExerciseHistory history, int index) {
  final counted = history.counted;
  return _latestIn(counted.where((session) => !session.isEasy), index) ??
      _latestIn(counted, index);
}

PastWarmup? _latestIn(Iterable<PreviousPerformance> sessions, int index) {
  PreviousPerformance? latest;
  LoggedSet? warmup;
  for (final session in sessions) {
    if (latest != null && !session.at.isAfter(latest.at)) continue;
    final set = _warmupAt(session, index);
    if (set == null) continue;
    latest = session;
    warmup = set;
  }
  if (latest == null || warmup == null) return null;
  return (
    weight: warmup.weight!.toDouble(),
    reps: warmup.reps!,
    working: _firstWorkingWeight(latest),
  );
}

LoggedSet? _warmupAt(PreviousPerformance session, int index) {
  for (final set in session.sets) {
    if (set.type == SetType.warmup &&
        set.index == index &&
        (set.weight ?? 0) > 0 &&
        (set.reps ?? 0) > 0) {
      return set;
    }
  }
  return null;
}

/// The weight of the first working set of [session] that has one: what
/// its warm-ups led up to.
double? _firstWorkingWeight(PreviousPerformance session) {
  LoggedSet? first;
  for (final set in session.sets) {
    if (set.type != SetType.working || (set.weight ?? 0) <= 0) continue;
    if (first == null || set.index < first.index) first = set;
  }
  return first?.weight?.toDouble();
}
