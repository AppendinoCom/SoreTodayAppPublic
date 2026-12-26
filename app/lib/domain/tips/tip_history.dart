import '../model/planned_set.dart';
import '../model/previous_performance.dart';
import '../model/week_kind.dart';
import '../model/workout.dart';
import '../run/week_kinds.dart';
import '../wellness/workout_readiness.dart';
import 'plausible_sets.dart';

/// From this target RIR on a set is a deload set: it is suggested lighter
/// and is not a reference for progress.
const deloadRir = 3;

/// A set that says something about strength: a real weight, and not a
/// deload set.
bool _isReference(LoggedSet set) =>
    (set.weight ?? 0) > 0 && (set.rir == null || set.rir! < deloadRir);

/// A set of a bodyweight exercise done with no added weight that says
/// something about strength: reps, and not a deload set.
bool _isUnloadedReference(LoggedSet set) =>
    (set.weight ?? 0) <= 0 &&
    (set.reps ?? 0) > 0 &&
    (set.rir == null || set.rir! < deloadRir);

/// What the tips know about the past of one exercise.
class ExerciseHistory {
  const ExerciseHistory({this.sessions = const [], this.resetAt});

  /// The earlier trainings of the exercise, in any order, without the
  /// workout that is being done now.
  final List<PreviousPerformance> sessions;

  /// When the lifter chose "use as new reference", if ever.
  final DateTime? resetAt;

  /// The sessions that still count: the one the reference was taken on (the
  /// last one started before [resetAt]) and everything after it, without
  /// the sets no lifter could have done (`withoutOutliers`: a test entry
  /// of `999 × 999` must not drive a tip or a placeholder).
  List<PreviousPerformance> get counted {
    final plausible = withoutOutliers(sessions);
    if (resetAt == null) return plausible;
    final reference = referenceStart([
      for (final session in sessions) session.at,
    ], resetAt);
    return [
      for (final session in plausible)
        if (reference == null || !session.at.isBefore(reference)) session,
    ];
  }

  /// The best earlier performance of one set: the heaviest, then the one
  /// with most reps, then the most recent. Deload sets, sets without a
  /// weight and everything before the reference do not count, nor does
  /// what was done in an intro or a deload week or made lighter for
  /// Readiness: progress goes on from the last normal session. Only when
  /// no normal session counts yet does an intro week stand in, as the
  /// start to build on, and then a session made lighter.
  LoggedSet? best(SetType type, int index) =>
      _bestOfKinds(type, index, unloaded: false);

  LoggedSet? _bestOfKinds(SetType type, int index, {required bool unloaded}) {
    final counted = this.counted;
    for (final counts in <bool Function(PreviousPerformance)>[
      (session) => !session.isEasy,
      (session) => session.weekKind == WeekKind.intro,
      (session) => session.madeLighter && !session.weekKind.isEasy,
    ]) {
      final best = _bestIn(
        counted.where(counts),
        type,
        index,
        unloaded: unloaded,
      );
      if (best != null) return best;
    }
    return null;
  }

  /// The best earlier performance of one set done with no added weight
  /// (a bodyweight exercise): the most reps, then the most recent. The
  /// same sessions count as for [best].
  LoggedSet? bestUnloaded(SetType type, int index) =>
      _bestOfKinds(type, index, unloaded: true);

  static LoggedSet? _bestIn(
    Iterable<PreviousPerformance> sessions,
    SetType type,
    int index, {
    bool unloaded = false,
  }) {
    LoggedSet? best;
    for (final session in sessions) {
      for (final set in session.sets) {
        final counts = unloaded ? _isUnloadedReference(set) : _isReference(set);
        if (set.type != type || set.index != index || !counts) continue;
        if (best == null || _beats(set, best)) best = set;
      }
    }
    return best;
  }

  /// The most recent earlier performance of one set, deload sets included;
  /// what a slot logged as text (a band colour) shows as "last time".
  LoggedSet? latest(SetType type, int index) {
    LoggedSet? latest;
    for (final session in counted) {
      for (final set in session.sets) {
        if (set.type != type || set.index != index) continue;
        if (latest == null || _doneAt(set).isAfter(_doneAt(latest))) {
          latest = set;
        }
      }
    }
    return latest;
  }

  /// When the exercise was last trained at all.
  DateTime? get lastTrainedAt {
    DateTime? last;
    for (final session in sessions) {
      for (final set in session.sets) {
        final at = _doneAt(set);
        if (last == null || at.isAfter(last)) last = at;
      }
    }
    return last;
  }
}

bool _beats(LoggedSet set, LoggedSet best) {
  final weight = set.weight ?? 0;
  final bestWeight = best.weight ?? 0;
  if (weight != bestWeight) return weight > bestWeight;
  final reps = set.reps ?? 0;
  final bestReps = best.reps ?? 0;
  if (reps != bestReps) return reps > bestReps;
  return _doneAt(set).isAfter(_doneAt(best));
}

DateTime _doneAt(LoggedSet set) {
  final modifiedAt = set.modifiedAt;
  return modifiedAt != null && modifiedAt.isAfter(set.loggedAt)
      ? modifiedAt
      : set.loggedAt;
}

/// The start of the training a progress reference reset at [resetAt]
/// makes the reference: the last of [starts] at or before it. `null`
/// without a reset, or when nothing was trained before it (then everything
/// after it counts).
DateTime? referenceStart(Iterable<DateTime> starts, DateTime? resetAt) {
  if (resetAt == null) return null;
  DateTime? reference;
  for (final start in starts) {
    if (start.isAfter(resetAt)) continue;
    if (reference == null || start.isAfter(reference)) reference = start;
  }
  return reference;
}

/// The past the tips of a workout need, as the database gives it: earlier
/// workouts, the reference resets and the last day anything was trained.
class TrainingHistory {
  const TrainingHistory({
    this.workouts = const [],
    this.resets = const {},
    this.lastTrainedAt,
    this.weekKinds = const WeekKinds(),
  });

  /// Earlier workouts with the exercises in question, in any order.
  final List<Workout> workouts;

  /// Exercise id to the moment its progress reference was reset.
  final Map<String, DateTime> resets;

  /// The last set logged of any exercise, outside the current workout.
  final DateTime? lastTrainedAt;

  /// Which of the [workouts] were done in an intro or a deload week.
  final WeekKinds weekKinds;

  /// The history of one exercise.
  ///
  /// With a [slotId], and when the exercise was already trained in that
  /// slot, only those trainings count: the same exercise planned on two
  /// days (heavy on one, light on the other) is then not compared across
  /// them, as the old app did. A slot trained for the first time falls
  /// back to everything known about the exercise.
  ExerciseHistory of(String exerciseId, {String? slotId}) {
    final all = <PreviousPerformance>[];
    final inSlot = <PreviousPerformance>[];
    for (final workout in workouts) {
      for (final exercise in workout.exercises) {
        if (exercise.exerciseId != exerciseId) continue;
        final session = PreviousPerformance(
          at: workout.startedAt,
          position: workout.position,
          sets: exercise.sets,
          weekKind: weekKinds.of(workout.position),
          madeLighter: easeOf(workout.readiness) == ReadinessEase.lighter,
        );
        all.add(session);
        if (slotId != null && exercise.slotId == slotId) inSlot.add(session);
      }
    }
    return ExerciseHistory(
      sessions: inSlot.isEmpty ? all : inSlot,
      resetAt: resets[exerciseId],
    );
  }
}

/// A break in training: more than this many whole days since the lifter
/// last trained.
const breakAfterDays = 10;

/// Whole days between the last training and [now] when they make a break
/// (more than [breakAfterDays]); `null` otherwise.
int? breakDaysSince(DateTime? lastTrainedAt, DateTime now) {
  if (lastTrainedAt == null) return null;
  final days = now.difference(lastTrainedAt).inDays;
  return days > breakAfterDays ? days : null;
}
