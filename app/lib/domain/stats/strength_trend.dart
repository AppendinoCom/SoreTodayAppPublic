import '../model/planned_set.dart';
import '../model/week_kind.dart';
import '../model/workout.dart';
import '../run/week_kinds.dart';
import 'one_rep_max.dart';
import 'training_sets.dart';

/// The span progress is read over: the [recent] weeks up to now against as
/// many weeks [earlier]. Both halves are the same length so that the same
/// amount of training is compared.
class ProgressWindow {
  ProgressWindow({required DateTime now, this.halfWeeks = 4})
    : to = now,
      middle = now.subtract(Duration(days: 7 * halfWeeks)),
      from = now.subtract(Duration(days: 14 * halfWeeks));

  final int halfWeeks;
  final DateTime from;
  final DateTime middle;
  final DateTime to;

  /// Whether [at] falls in the earlier half.
  bool isEarlier(DateTime at) => !at.isBefore(from) && at.isBefore(middle);

  /// Whether [at] falls in the recent half (up to and including now).
  bool isRecent(DateTime at) => !at.isBefore(middle) && !at.isAfter(to);
}

/// A change of an estimated max smaller than this share either way is
/// day-to-day noise, not progress or loss: a rep more or less at the same
/// weight moves an Epley estimate by about 3 %, a small plate on a heavy
/// lift by 1 to 2 %.
const strengthGainShare = 0.02;

/// A loss must be a little larger than a gain to count: one bad day must
/// not raise an alarm.
const strengthLossShare = 0.03;

/// The best set of a half of the window for one exercise.
class BestSet {
  const BestSet({
    required this.weight,
    required this.reps,
    required this.estimate,
    required this.at,
    this.rir,
  });

  final double weight;
  final int reps;

  /// Reps in reserve, when it was logged and counted.
  final num? rir;

  /// Estimated one-rep max, kilograms; for [TrendMeasure.highReps] the
  /// uncapped score, which is only good for comparing.
  final double estimate;
  final DateTime at;
}

/// Which way an exercise's estimated max went.
enum StrengthDirection { up, flat, down }

/// What an [ExerciseTrend] compares.
enum TrendMeasure {
  /// Estimated one-rep maxes, from sets of at most [oneRepMaxRepCap] reps.
  oneRepMax,

  /// High-rep work (an exercise only done past [oneRepMaxRepCap] reps in a
  /// half): the same Epley score without the rep cap. It is no one-rep max,
  /// but it rises with weight and with reps much as the estimate does (one
  /// rep more at 15 reps is about 2 %), so the same thresholds apply.
  highReps,
}

/// Reps past which even the high-rep score stops counting a set.
const highRepScoreCap = 50;

/// How one exercise moved between the two halves of a [ProgressWindow].
class ExerciseTrend {
  const ExerciseTrend({
    required this.exerciseId,
    required this.earlier,
    required this.recent,
    required this.sessions,
    required this.countsRir,
    this.measure = TrendMeasure.oneRepMax,
  });

  final String exerciseId;

  /// Whether the estimates are one-rep maxes or high-rep scores.
  final TrendMeasure measure;

  /// Best set of the earlier and of the recent half.
  final BestSet earlier;
  final BestSet recent;

  /// Sessions of the exercise in the whole window (normal weeks only).
  final int sessions;

  /// Whether reps in reserve were part of the estimates: only when every
  /// compared work set had one logged.
  final bool countsRir;

  /// Relative change of the estimated max, e.g. 0.04 for 4 % up.
  double get change => recent.estimate / earlier.estimate - 1;

  StrengthDirection get direction {
    if (change >= strengthGainShare) return StrengthDirection.up;
    if (change <= -strengthLossShare) return StrengthDirection.down;
    return StrengthDirection.flat;
  }
}

/// The straight working sets of every exercise in the window, by exercise
/// and half, leaving out intro and deload weeks (lighter on purpose),
/// warm-ups, and drop, partial and other continuation sets (they say
/// nothing of the heaviest the lifter can do).
class WindowSets {
  WindowSets._(this.window, this.earlier, this.recent, this.sessions);

  factory WindowSets.of(
    Iterable<Workout> workouts,
    ProgressWindow window, {
    WeekKinds weekKinds = const WeekKinds(),
  }) {
    final earlier = <String, List<(DateTime, LoggedSet)>>{};
    final recent = <String, List<(DateTime, LoggedSet)>>{};
    final sessions = <String, Set<String>>{};
    for (final workout in workouts) {
      final at = workout.startedAt;
      final half = window.isRecent(at)
          ? recent
          : window.isEarlier(at)
          ? earlier
          : null;
      if (half == null) continue;
      if (weekKinds.of(workout.position) != WeekKind.normal) continue;
      for (final exercise in workout.exercises) {
        final work = exercise.sets
            .where((set) => isWorkSet(set) && set.type == SetType.working)
            .toList();
        if (work.isEmpty) continue;
        (sessions[exercise.exerciseId] ??= {}).add(workout.id);
        (half[exercise.exerciseId] ??= []).addAll([
          for (final set in work) (at, set),
        ]);
      }
    }
    return WindowSets._(window, earlier, recent, sessions);
  }

  final ProgressWindow window;
  final Map<String, List<(DateTime, LoggedSet)>> earlier;
  final Map<String, List<(DateTime, LoggedSet)>> recent;
  final Map<String, Set<String>> sessions;

  /// Every exercise with work sets somewhere in the window.
  Iterable<String> get exerciseIds => sessions.keys;
}

/// The trend of [exerciseId], or `null` when the window cannot tell one:
/// it was not done in both halves (new, dropped or swapped for another),
/// it was done fewer than [minSessions] times, or no set has a weight and
/// at most [oneRepMaxRepCap] reps.
///
/// With [highReps], an exercise that lacks such a set in a half is
/// compared by the high-rep score instead ([TrendMeasure.highReps]), in
/// both halves alike.
ExerciseTrend? exerciseTrendOf(
  String exerciseId,
  WindowSets sets, {
  int minSessions = 3,
  bool highReps = false,
}) {
  final earlier = sets.earlier[exerciseId];
  final recent = sets.recent[exerciseId];
  final sessions = sets.sessions[exerciseId]?.length ?? 0;
  if (earlier == null || recent == null || sessions < minSessions) {
    return null;
  }
  final countsRir = [...earlier, ...recent].every((e) => e.$2.rir != null);
  var measure = TrendMeasure.oneRepMax;
  var before = _best(earlier, countsRir: countsRir);
  var after = _best(recent, countsRir: countsRir);
  if ((before == null || after == null) && highReps) {
    measure = TrendMeasure.highReps;
    before = _best(earlier, countsRir: countsRir, maxReps: highRepScoreCap);
    after = _best(recent, countsRir: countsRir, maxReps: highRepScoreCap);
  }
  if (before == null || after == null) return null;
  return ExerciseTrend(
    exerciseId: exerciseId,
    earlier: before,
    recent: after,
    sessions: sessions,
    countsRir: countsRir,
    measure: measure,
  );
}

/// The set with the highest estimated max. With [countsRir] the reps in
/// reserve are added to the reps done: 8 reps with 2 left in the tank say
/// what 10 reps to failure would.
BestSet? _best(
  List<(DateTime, LoggedSet)> sets, {
  required bool countsRir,
  int maxReps = oneRepMaxRepCap,
}) {
  BestSet? best;
  for (final (at, set) in sets) {
    final weight = set.weight, reps = set.reps;
    if (weight == null || reps == null) continue;
    final rir = countsRir ? set.rir : null;
    final effort = reps + (rir == null ? 0 : rir.round().clamp(0, 5));
    final estimate = estimateOneRepMax(weight, effort, maxReps: maxReps);
    if (estimate == null) continue;
    if (best != null && estimate <= best.estimate) continue;
    best = BestSet(
      weight: weight.toDouble(),
      reps: reps,
      rir: rir,
      estimate: estimate,
      at: at,
    );
  }
  return best;
}

/// The lifts the lifter does most in the window that have a one-rep-max
/// trend, most sessions first, at most [count]. High-rep trends are left
/// out: the card shows estimated maxes.
List<ExerciseTrend> keyLifts(Iterable<ExerciseTrend> trends, {int count = 4}) {
  final sorted =
      [
        for (final trend in trends)
          if (trend.measure == TrendMeasure.oneRepMax) trend,
      ]..sort((a, b) {
        final bySessions = b.sessions.compareTo(a.sessions);
        return bySessions != 0
            ? bySessions
            : b.recent.estimate.compareTo(a.recent.estimate);
      });
  return sorted.take(count).toList();
}

/// Whether strength held across [lifts]: the middle change of them is
/// no worse than [strengthLossShare] down. `null` without lifts.
bool? strengthKept(List<ExerciseTrend> lifts) {
  if (lifts.isEmpty) return null;
  return medianOf([for (final lift in lifts) lift.change]) > -strengthLossShare;
}

/// The middle value of [values] (the mean of the two middle ones for an
/// even count); [values] must not be empty.
double medianOf(List<double> values) {
  final sorted = [...values]..sort();
  final middle = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[middle]
      : (sorted[middle - 1] + sorted[middle]) / 2;
}
