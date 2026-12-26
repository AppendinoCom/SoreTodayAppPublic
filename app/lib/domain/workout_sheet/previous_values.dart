import '../model/planned_set.dart';
import '../model/previous_performance.dart';
import '../model/workout.dart';
import '../tips/tip_history.dart';

/// The earlier set an empty set row shows in its fields, chosen as the old
/// SoreToday app chose its placeholders:
///
/// - only sets of the same kind and position ([type], [index]),
/// - only from the sessions that still count (from the latest progress
///   reference on, see [ExerciseHistory.counted]); the workout being done
///   is not part of [history],
/// - only from normal weeks while there is one: an intro or a deload week
///   shows only when nothing else was done yet,
/// - no deload sets (a logged RIR of 3 or more) and no sets kept without
///   any value (a skipped set),
/// - the heaviest, then the one with most reps (or seconds), then the most
///   recent;
/// - an exercise logged as text ([byText], a band colour), or one whose
///   sets hold no weight at all, shows the most recent instead.
LoggedSet? previousValueOf(
  ExerciseHistory history,
  SetType type,
  int index, {
  bool byText = false,
}) {
  final counted = history.counted;
  final normal = [
    for (final session in counted)
      if (!session.weekKind.isEasy) session,
  ];
  final judged = _candidates(normal, type, index);
  final candidates = judged.isEmpty
      ? _candidates(counted, type, index)
      : judged;
  if (candidates.isEmpty) return null;
  final weighed = [
    for (final set in candidates)
      if (set.weight != null) set,
  ];
  if (byText || weighed.isEmpty) {
    return candidates.reduce((a, b) => _doneAt(b).isAfter(_doneAt(a)) ? b : a);
  }
  return weighed.reduce((best, set) => _beats(set, best) ? set : best);
}

List<LoggedSet> _candidates(
  List<PreviousPerformance> sessions,
  SetType type,
  int index,
) => [
  for (final session in sessions)
    for (final set in session.sets)
      if (set.type == type &&
          set.index == index &&
          _hasValue(set) &&
          !_isDeload(set))
        set,
];

bool _hasValue(LoggedSet set) =>
    set.weight != null ||
    (set.weightText?.trim().isNotEmpty ?? false) ||
    set.reps != null ||
    set.seconds != null;

bool _isDeload(LoggedSet set) => set.rir != null && set.rir! >= deloadRir;

bool _beats(LoggedSet set, LoggedSet best) {
  if (set.weight! != best.weight!) return set.weight! > best.weight!;
  final count = set.reps ?? set.seconds ?? 0;
  final bestCount = best.reps ?? best.seconds ?? 0;
  if (count != bestCount) return count > bestCount;
  return _doneAt(set).isAfter(_doneAt(best));
}

DateTime _doneAt(LoggedSet set) {
  final modifiedAt = set.modifiedAt;
  return modifiedAt != null && modifiedAt.isAfter(set.loggedAt)
      ? modifiedAt
      : set.loggedAt;
}
