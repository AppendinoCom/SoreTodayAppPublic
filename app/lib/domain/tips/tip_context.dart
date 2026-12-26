import 'dart:math' as math;

import '../model/planned_set.dart';
import '../model/week_kind.dart';
import '../model/workout.dart';
import '../epley.dart';
import '../progression/percent_load.dart';
import '../wellness/workout_readiness.dart';
import 'deload_week.dart';
import 'tip.dart';
import 'tip_history.dart';
import 'weight_grid.dart';

/// The facts every rule of a slot's tips works from. Built once per slot by
/// `suggestSets`; not meant to be used from outside the tips.
class TipContext {
  TipContext({
    required this.plan,
    required this.logged,
    required this.history,
    required this.grid,
    required this.now,
    this.lastTrainedAt,
    this.isCompound = false,
    this.week = WeekEffort.none,
    this.ruleWeight,
    this.ease = ReadinessEase.none,
    this.max,
  });

  /// The planned sets of the slot, in plan order.
  final List<PlannedSet> plan;

  /// The sets of the slot logged in the current workout.
  final List<LoggedSet> logged;
  final ExerciseHistory history;
  final WeightGrid grid;
  final DateTime now;

  /// The last set of any exercise before this workout.
  final DateTime? lastTrainedAt;
  final bool isCompound;

  /// What the program says about the week, for telling a deload.
  final WeekEffort week;

  /// The weight the slot's progression rule asks for today, if it has one:
  /// the warm-ups count from it.
  final double? ruleWeight;

  /// How the workout is eased for the day's Readiness (rule 4a).
  final ReadinessEase ease;

  /// The one-rep max the planned percentages count from, when it is known.
  final double? max;

  /// What [set] asks for by its percentage, the lower end of a range;
  /// `null` without one, or without a known maximum.
  double? percentWeight(PlannedSet set) {
    final percent = set.percent, max = this.max;
    if (percent == null || max == null) return null;
    return PercentLoad(max: max, grid: grid).of(percent).from;
  }

  /// The weight the plan itself gives the first working set.
  late final double? plannedWeight = working.isEmpty
      ? null
      : percentWeight(working.first);

  late final List<PlannedSet> warmups = _ofType(SetType.warmup);
  late final List<PlannedSet> working = _ofType(SetType.working);

  List<PlannedSet> _ofType(SetType type) => [
    for (final set in plan)
      if (set.type == type) set,
  ];

  /// The highest target RIR of the working sets; with effort hidden, of
  /// the ones the plan stores (see [WeekEffort.storedRirs]); 0 when none
  /// has one.
  late final num maxRir =
      highestWorkingRir(working) ??
      week.storedRirs.nonNulls.fold<num?>(
        null,
        (high, rir) => high == null || rir > high ? rir : high,
      ) ??
      0;

  /// The target RIR of working set [index]: its own, or with effort hidden
  /// the one the plan stores for it.
  num? targetRirOf(int index) =>
      working[index].rir ??
      (index < week.storedRirs.length ? week.storedRirs[index] : null);

  /// The week is marked a deload, or, when its kind was never set, is
  /// lighter than the one before (see [isDeloadWeek]).
  late final bool isDeload = isDeloadWeek(maxRir, week);

  /// The week is marked an intro week: weights stay where they were, and
  /// nothing pushes for more.
  late final bool isIntro = !isDeload && week.kind == WeekKind.intro;

  /// What the week is for when it is an easy one, for the banner.
  late final WeekKind? easyWeek = isDeload
      ? WeekKind.deload
      : isIntro
      ? WeekKind.intro
      : null;

  /// Days since the last training when it is a break. A deload or an intro
  /// week is never treated as one: it is light already.
  late final int? breakDays = easyWeek != null
      ? null
      : breakDaysSince(lastTrainedAt ?? history.lastTrainedAt, now);

  /// The workout is kept or made lighter for Readiness and the week is
  /// not an easy one (which wins over it): no increase from history or a
  /// rule (rule 4a).
  late final bool eased = ease != ReadinessEase.none && easyWeek == null;

  /// The set of the current workout, when it was logged with a weight.
  LoggedSet? done(SetType type, int index) {
    for (final set in logged) {
      if (set.type == type && set.index == index && (set.weight ?? 0) > 0) {
        return set;
      }
    }
    return null;
  }

  /// The best earlier performance of a working set.
  LoggedSet? best(int index) => history.best(SetType.working, index);

  /// The weight the first working set is expected to go at today: its best
  /// earlier weight, or, when the top of the rep range was reached with
  /// it, the heavier weight Epley gives for that top. Warm-ups are counted
  /// from it. No projection in a deload, an intro week or after a break.
  /// A weight the plan gives as a percentage is that weight.
  late final double? projectedWeight = () {
    if (ruleWeight != null && easyWeek == null) return ruleWeight;
    if (plannedWeight != null) return plannedWeight;
    for (final (index, set) in working.indexed) {
      final best = this.best(index);
      if (best == null) continue;
      final weight = best.weight!.toDouble();
      final reps = best.reps;
      final top = set.reps?.max;
      if (easyWeek != null ||
          breakDays != null ||
          eased ||
          reps == null ||
          top == null) {
        return weight;
      }
      if (reps < top) return weight;
      final projected = epleyProjection(weight, reps, top);
      return projected > weight ? grid.nearest(projected) : weight;
    }
    return null;
  }();

  /// A tip for a planned [set], with its rep range and target RIR.
  SetTip tip(
    PlannedSet set,
    int index,
    TipReason reason, {
    double? weight,
    int? repsMin,
    int? repsMax,
    num? rir,
    double? baseWeight,
    int? baseReps,
    int? repsOff,
    double? factor,
    PercentTarget? percent,
    double? oneRepMax,
  }) => SetTip(
    type: set.type,
    index: index,
    reason: reason,
    weight: weight,
    repsMin: repsMin ?? set.reps?.min,
    repsMax: repsMax ?? set.reps?.max,
    rir: rir ?? set.rir,
    baseWeight: baseWeight,
    baseReps: baseReps,
    repsOff: repsOff,
    factor: factor,
    percent: percent,
    oneRepMax: oneRepMax,
  );
}

/// The share of the usual weight a set with target [rir] is done at:
/// 80 % at RIR 3, 70 % at RIR 4, 60 % from RIR 5 on, and all of it below 3.
///
/// These are the shares of the rules document. The old app's code took one
/// step less off (90, 80, 70 %), against its own comments.
double deloadShare(num? rir) =>
    rir == null || rir < deloadRir ? 1 : math.max(0.6, 1 - (rir - 1) * 0.1);

/// The share of a set in a week the lifter marked a deload: as for RIR 3
/// at least, so a deload whose plan keeps a hard target, or sets none,
/// still goes lighter.
double markedDeloadShare(num? rir) =>
    deloadShare(math.max(rir ?? deloadRir, deloadRir));
