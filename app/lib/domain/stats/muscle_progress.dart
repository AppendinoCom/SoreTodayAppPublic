import '../model/exercise.dart';
import '../model/week_kind.dart';
import '../model/workout.dart';
import '../recovery/muscle_load.dart';
import '../run/week_kinds.dart';
import 'muscle_volume.dart';
import 'strength_trend.dart';

/// Where a muscle stands over the recent weeks.
enum MuscleStatus {
  /// Its lifts are going up.
  progressing,

  /// Its lifts held while the lifter did clearly less for it, or its lifts
  /// disagree (one up, one down): nothing to worry about yet.
  holding,

  /// Its lifts stayed where they were although the work for it did not
  /// drop: the same work no longer brings more.
  stagnating,

  /// Its lifts went down.
  declining,

  /// The window cannot tell; see [NoTrendReason].
  notEnoughData,
}

/// Why a muscle has no trend.
enum NoTrendReason {
  /// None of its exercises was done in the recent half of the window.
  notTrainedRecently,

  /// It was trained, but none of its lifts was done in both halves of the
  /// window often enough (new or swapped exercises, a short history).
  tooFewSessions,

  /// Its lifts have no weight to compare (body weight, bands, timed).
  noLoads,
}

/// When the work for a muscle dropped below this share of what it was,
/// unchanged lifts count as held rather than stuck.
const lessWorkShare = 0.8;

/// One muscle's progress over a [ProgressWindow].
class MuscleProgress {
  const MuscleProgress({
    required this.muscle,
    required this.status,
    required this.lifts,
    required this.earlierSetsPerWeek,
    required this.recentSetsPerWeek,
    this.change,
    this.noTrendReason,
  });

  final String muscle;
  final MuscleStatus status;

  /// The middle change of its lifts' estimated maxes; `null` without one.
  final double? change;

  /// Its lifts with a trend, biggest gain first.
  final List<ExerciseTrend> lifts;

  /// Credited sets per trained week (secondary muscles half a set), in the
  /// earlier and the recent half: weeks without any workout are left out,
  /// so a holiday does not read as less work.
  final double earlierSetsPerWeek;
  final double recentSetsPerWeek;

  final NoTrendReason? noTrendReason;

  /// Relative change of the weekly sets; `null` when there were none
  /// before.
  double? get setsChange => earlierSetsPerWeek <= 0
      ? null
      : recentSetsPerWeek / earlierSetsPerWeek - 1;

  /// The lift that gained most, and the one that lost most.
  ExerciseTrend? get best => lifts.isEmpty ? null : lifts.first;
  ExerciseTrend? get worst => lifts.isEmpty ? null : lifts.last;
}

/// The progress of every muscle the lifter trained on purpose (as a
/// primary muscle of an exercise) in [window], either half, worst news first: declining, stagnating, holding, progressing,
/// then those without a trend; by name within each.
///
/// A muscle's lifts are the exercises that name it (or its region) as a
/// primary muscle, with the muscles [exercises] gives them now. Each lift
/// compares its best straight working set of the recent half with that of
/// the earlier half (see [exerciseTrendOf]); a lift only done for more than
/// twelve reps compares its high-rep score instead, so isolation work in
/// high rep ranges still tells progress. The muscle follows the middle
/// change of its lifts, so one odd lift does not decide it.
List<MuscleProgress> muscleProgressOf(
  Iterable<Workout> workouts,
  Map<String, Exercise> exercises,
  ProgressWindow window, {
  WeekKinds weekKinds = const WeekKinds(),
}) {
  final inWindow = workouts.where(
    (w) => window.isEarlier(w.startedAt) || window.isRecent(w.startedAt),
  );
  final sets = WindowSets.of(inWindow, window, weekKinds: weekKinds);
  final trends = <String, ExerciseTrend?>{
    for (final id in sets.exerciseIds)
      id: exerciseTrendOf(id, sets, highReps: true),
  };
  final volume = _HalfVolume.of(inWindow, exercises, window, weekKinds);
  final liftsOf = <String, List<ExerciseTrend>>{};
  final trainedRecently = <String>{}, trained = <String>{};
  for (final id in sets.exerciseIds) {
    final exercise = exercises[id];
    if (exercise == null) continue;
    for (final muscle in _primaryMusclesOf(exercise)) {
      trained.add(muscle);
      if (sets.recent.containsKey(id)) trainedRecently.add(muscle);
      final trend = trends[id];
      if (trend != null) (liftsOf[muscle] ??= []).add(trend);
    }
  }
  final progress = [
    for (final muscle in trained)
      _progressOf(
        muscle,
        liftsOf[muscle] ?? const [],
        earlier: volume.earlierPerWeek(muscle),
        recent: volume.recentPerWeek(muscle),
        trainedRecently: trainedRecently.contains(muscle),
        hasLoads: _hasLoads(muscle, sets, exercises),
      ),
  ];
  return progress..sort(_byConcern);
}

MuscleProgress _progressOf(
  String muscle,
  List<ExerciseTrend> lifts, {
  required double earlier,
  required double recent,
  required bool trainedRecently,
  required bool hasLoads,
}) {
  final sorted = [...lifts]..sort((a, b) => b.change.compareTo(a.change));
  MuscleProgress make(
    MuscleStatus status, {
    double? change,
    NoTrendReason? why,
  }) => MuscleProgress(
    muscle: muscle,
    status: status,
    change: change,
    lifts: sorted,
    earlierSetsPerWeek: earlier,
    recentSetsPerWeek: recent,
    noTrendReason: why,
  );
  if (!trainedRecently) {
    return make(
      MuscleStatus.notEnoughData,
      why: NoTrendReason.notTrainedRecently,
    );
  }
  if (sorted.isEmpty) {
    return make(
      MuscleStatus.notEnoughData,
      why: hasLoads ? NoTrendReason.tooFewSessions : NoTrendReason.noLoads,
    );
  }
  final change = medianOf([for (final lift in sorted) lift.change]);
  final ups = sorted.where((l) => l.direction == StrengthDirection.up).length;
  final downs = sorted
      .where((l) => l.direction == StrengthDirection.down)
      .length;
  if (change >= strengthGainShare) {
    return make(MuscleStatus.progressing, change: change);
  }
  if (change <= -strengthLossShare) {
    return make(MuscleStatus.declining, change: change);
  }
  final lessWork = earlier > 0 && recent < earlier * lessWorkShare;
  final mixed = ups > 0 && downs > 0;
  return make(
    lessWork || mixed ? MuscleStatus.holding : MuscleStatus.stagnating,
    change: change,
  );
}

int _byConcern(MuscleProgress a, MuscleProgress b) {
  int rank(MuscleStatus status) => switch (status) {
    MuscleStatus.declining => 0,
    MuscleStatus.stagnating => 1,
    MuscleStatus.holding => 2,
    MuscleStatus.progressing => 3,
    MuscleStatus.notEnoughData => 4,
  };
  final byRank = rank(a.status).compareTo(rank(b.status));
  return byRank != 0 ? byRank : a.muscle.compareTo(b.muscle);
}

/// The followed muscles [exercise] names as primary, a region's name
/// spread over its muscles.
Set<String> _primaryMusclesOf(Exercise exercise) => {
  for (final muscle in exercise.primaryMuscles) ...muscleShares(muscle).keys,
};

bool _hasLoads(
  String muscle,
  WindowSets sets,
  Map<String, Exercise> exercises,
) {
  for (final id in sets.exerciseIds) {
    final exercise = exercises[id];
    if (exercise == null || !_primaryMusclesOf(exercise).contains(muscle)) {
      continue;
    }
    final all = [...?sets.earlier[id], ...?sets.recent[id]];
    if (all.any((e) => (e.$2.weight ?? 0) > 0 && (e.$2.reps ?? 0) > 0)) {
      return true;
    }
  }
  return false;
}

/// Credited sets per muscle in each half and the weeks trained in each.
class _HalfVolume {
  _HalfVolume(
    this._earlier,
    this._recent,
    this._earlierWeeks,
    this._recentWeeks,
  );

  factory _HalfVolume.of(
    Iterable<Workout> workouts,
    Map<String, Exercise> exercises,
    ProgressWindow window,
    WeekKinds weekKinds,
  ) {
    final earlier = <String, double>{}, recent = <String, double>{};
    final earlierWeeks = <int>{}, recentWeeks = <int>{};
    for (final workout in workouts) {
      if (weekKinds.of(workout.position) != WeekKind.normal) continue;
      final isRecent = window.isRecent(workout.startedAt);
      final week = workout.startedAt.difference(window.from).inDays ~/ 7;
      final into = isRecent ? recent : earlier;
      var credited = 0.0;
      for (final exercise in workout.exercises) {
        final known = exercises[exercise.exerciseId];
        if (known == null) continue;
        final sets = exercise.sets.fold<double>(0, (s, e) => s + setCredit(e));
        credited += sets;
        for (final MapEntry(key: muscle, value: share) in volumeShares(
          known,
        ).entries) {
          into[muscle] = (into[muscle] ?? 0) + sets * share;
        }
      }
      if (credited > 0) {
        (isRecent ? recentWeeks : earlierWeeks).add(week);
      }
    }
    return _HalfVolume(
      earlier,
      recent,
      earlierWeeks.length,
      recentWeeks.length,
    );
  }

  final Map<String, double> _earlier, _recent;
  final int _earlierWeeks, _recentWeeks;

  double earlierPerWeek(String muscle) =>
      _earlierWeeks == 0 ? 0 : (_earlier[muscle] ?? 0) / _earlierWeeks;

  double recentPerWeek(String muscle) =>
      _recentWeeks == 0 ? 0 : (_recent[muscle] ?? 0) / _recentWeeks;
}
