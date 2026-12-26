import '../model/planned_set.dart';
import 'tip.dart';
import 'tip_context.dart';
import 'warmup_history.dart';
import 'weight_grid.dart';

/// A warm-up more than this far (as a share) from its tip counts as the
/// lifter's own choice, and the following tips move with it.
const warmupTolerance = 0.1;

const _shares = [
  [0.6],
  [0.5, 0.7],
  [0.45, 0.65, 0.85],
  [0.45, 0.6, 0.75, 0.85],
];

const _reps = [
  [(6, 10)],
  [(6, 10), (4, 6)],
  [(6, 10), (4, 6), (3, 4)],
  [(6, 10), (4, 6), (3, 5), (2, 4)],
];

/// The share of the working weight the warm-up at [index] of [count] is
/// done at. A fifth and later warm-up repeat the fourth.
double warmupShare(int count, int index) => _at(_shares, count, index);

/// The reps (from, to) of the warm-up at [index] of [count].
(int, int) warmupReps(int count, int index) => _at(_reps, count, index);

T _at<T>(List<List<T>> table, int count, int index) {
  final row = table[count.clamp(1, table.length) - 1];
  return row[index.clamp(0, row.length - 1)];
}

/// The tips of the warm-up sets, lighter in a deload:
///
/// - a warm-up the lifter did before at the same position follows what
///   they did ([pastWarmup]): their reps, and their weight moved in
///   proportion to the change of the working weight since then: from the
///   first working set of that day to [working], the tip of today's first
///   working set (`warmupHistory`);
/// - one they never did is a share ([warmupShare], [warmupReps]) of the
///   weight expected for the first working set
///   ([TipContext.projectedWeight]);
///
/// and both are rescaled once the lifter logged a warm-up today more than
/// 10 % off its tip. Nothing without a working weight to count from.
List<SetTip?> warmupTips(TipContext context, {double? working}) {
  final count = context.warmups.length;
  final projected = context.projectedWeight;
  if (projected == null) return List.filled(count, null);
  // A percentage is lighter in a deload by itself.
  final share = context.plannedWeight != null
      ? projected
      : projected * deloadShare(context.maxRir);
  final expected = _expected(context, share: share, past: working ?? share);
  return [for (var i = 0; i < count; i++) _tip(context, i, expected)];
}

/// What a warm-up is expected to be today, before today's warm-ups move it.
typedef _Expected = ({
  double weight,
  int repsMin,
  int repsMax,
  PastWarmup? past,
  double factor,
});

/// The expected warm-ups: shares of [share], or the lifter's own earlier
/// warm-ups moved to a first working set of [past].
List<_Expected> _expected(
  TipContext context, {
  required double share,
  required double past,
}) {
  final count = context.warmups.length;
  final grid = context.grid;
  return [
    for (var i = 0; i < count; i++)
      switch (pastWarmup(context.history, i)) {
        final done? => _fromPast(done, past, grid),
        null => (
          weight: grid.nearest(share * warmupShare(count, i)),
          repsMin: warmupReps(count, i).$1,
          repsMax: warmupReps(count, i).$2,
          past: null,
          factor: warmupShare(count, i),
        ),
      },
  ];
}

/// A warm-up done before, moved with the working weight: the weight the
/// lifter chose stays as it was while the change is under half a step,
/// so a ramp of 27, 37, 47 and 52 kg is not rounded to 27.5 and 52.5;
/// but a weight off the step the lifter picked ([WeightGrid.keeps]) goes
/// to the step, so with whole kilos a past 27.5 kg becomes 28.
_Expected _fromPast(PastWarmup past, double working, WeightGrid grid) {
  final then = past.working;
  final ratio = then == null || then <= 0 ? 1.0 : working / then;
  final scaled = past.weight * ratio;
  final keep =
      (scaled - past.weight).abs() < grid.step / 2 && grid.keeps(past.weight);
  return (
    weight: keep ? past.weight : grid.nearest(scaled),
    repsMin: past.reps,
    repsMax: past.reps,
    past: past,
    factor: ratio,
  );
}

SetTip _tip(TipContext context, int index, List<_Expected> expected) {
  final planned = expected[index];
  final ratio = _ratioBefore(context, index, expected);
  final fromPast = planned.past != null;
  return context.tip(
    context.warmups[index],
    index,
    ratio != null
        ? TipReason.warmupAdjusted
        : fromPast
        ? TipReason.warmupHistory
        : TipReason.warmup,
    weight: ratio == null
        ? planned.weight
        : context.grid.nearest(planned.weight * ratio),
    repsMin: planned.repsMin,
    repsMax: planned.repsMax,
    baseWeight: ratio != null
        ? planned.weight
        : fromPast
        ? planned.past!.weight
        : null,
    baseReps: planned.past?.reps,
    factor: planned.factor,
  );
}

/// What the lifter did in the last warm-up logged before [index], as a
/// share of its expected weight; `null` when nothing was logged or it was
/// within the tolerance.
double? _ratioBefore(TipContext context, int index, List<_Expected> expected) {
  for (var i = index - 1; i >= 0; i--) {
    final done = context.done(SetType.warmup, i);
    if (done == null) continue;
    if (expected[i].weight <= 0) return null;
    return _offRatio(done.weight! / expected[i].weight);
  }
  return null;
}

/// How today's warm-ups went against what was expected of them: the last
/// logged warm-up's weight over its expected weight (the lifter's own
/// warm-up of before moved to [working], the first working weight history
/// suggests, or a share of the projected weight). `null` when no warm-up
/// is logged, or the lifter stayed within 10 % of it, so rounding never
/// counts as "stronger today".
double? warmupRatio(TipContext context, {double? working}) {
  final count = context.warmups.length;
  final projected = context.projectedWeight;
  if (projected == null) return null;
  final expected = _expected(
    context,
    share: projected,
    past: working ?? projected,
  );
  for (var i = count - 1; i >= 0; i--) {
    final done = context.done(SetType.warmup, i);
    if (done == null) continue;
    final weight = expected[i].weight;
    return weight <= 0 ? null : _offRatio(done.weight! / weight);
  }
  return null;
}

/// Exactly 10 % off still counts as following the tip.
double? _offRatio(double ratio) =>
    (ratio - 1).abs() <= warmupTolerance + 1e-9 ? null : ratio;
