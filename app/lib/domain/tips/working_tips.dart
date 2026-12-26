import 'dart:math' as math;

import '../model/planned_set.dart';
import '../model/week_kind.dart';
import '../model/workout.dart';
import '../epley.dart';
import 'readiness_tips.dart';
import 'tip.dart';
import 'tip_context.dart';
import 'warmup_tips.dart';

/// A heavier weight from history is at most this many steps up at once
/// (10 kg, 20 lb).
const maxIncreaseSteps = 4;

/// A weight lowered inside a workout never goes under this share of the
/// weight just used.
const sessionFloor = 0.8;

/// The target RIR assumed for a working set that names none; it makes the
/// tips of such a set a little careful.
const assumedRir = 2;

/// The tips of the working sets. For each set, in this order:
///
/// 1. a deload: a share of the best earlier weight, and nothing else;
///    an intro week: the weight of before, never more ([_introTip]);
/// 2. what the previous working set of today says ([_sessionTip]);
/// 3. what the best earlier performance says ([_historyTip]), raised when
///    today's warm-ups ask for even more;
/// 4. what today's warm-ups say, when history has no weight change to offer.
List<SetTip?> workingTips(TipContext context) {
  final count = context.working.length;
  final history = [
    for (var i = 0; i < count; i++)
      easedHistoryTip(context, i, _historyTip(context, i)),
  ];
  if (context.isDeload) return history;
  // The lifter's own warm-ups of before are moved to the weight history
  // suggests for the first set.
  if (context.isIntro) {
    final ratio = warmupRatio(context, working: history.firstOrNull?.weight);
    return [for (var i = 0; i < count; i++) _introTip(context, i, ratio)];
  }
  // After a break or on a Readiness day nothing from history or the
  // warm-ups raises a weight.
  final held = context.breakDays != null || context.eased;
  if (!held) _syncToHeaviest(context, history);
  final ratio = held
      ? null
      : warmupRatio(context, working: history.firstOrNull?.weight);
  return [
    for (var i = 0; i < count; i++)
      easedSessionTip(context, _sessionTip(context, i)) ??
          _withWarmups(context, i, history[i], ratio),
  ];
}

/// From the best earlier performance of the set: heavier when the top of
/// the range was reached, lighter when the reps fell under it, otherwise
/// the same weight for more reps. In a deload a share of it; after a break
/// the same weight again.
SetTip? _historyTip(TipContext context, int index) {
  final set = context.working[index];
  final best = context.best(index);
  final reps = best?.reps ?? 0;
  if (best == null || reps <= 0) return null;
  final weight = best.weight!.toDouble();
  SetTip tip(TipReason reason, {double? to, double? factor, int? off}) =>
      context.tip(
        set,
        index,
        reason,
        weight: to ?? weight,
        baseWeight: weight,
        baseReps: reps,
        factor: factor,
        repsOff: off,
      );

  if (context.isDeload) {
    final share = context.week.kind == WeekKind.deload
        ? markedDeloadShare(context.targetRirOf(index))
        : deloadShare(context.targetRirOf(index));
    return tip(
      TipReason.deload,
      to: context.grid.nearest(weight * share),
      factor: share,
    );
  }
  if (context.breakDays != null) return tip(TipReason.afterBreak);
  final low = set.reps?.min;
  final top = set.reps?.max;
  if (low == null || top == null) return null;
  if (reps >= top) {
    return tip(
      TipReason.historyIncrease,
      to: _increased(context, weight, reps, top),
      off: reps - top,
    );
  }
  if (reps < low) {
    final lighter = context.grid.nearest(weight - context.grid.step);
    return tip(
      TipReason.historyDecrease,
      to: lighter < weight ? lighter : context.grid.below(weight) ?? weight,
      off: reps - low,
    );
  }
  return context.tip(
    set,
    index,
    TipReason.aimHigher,
    weight: weight,
    repsMin: top,
    repsMax: top,
    baseWeight: weight,
    baseReps: reps,
  );
}

/// A set of an intro week: the weight of the set before it today, or else
/// of its best earlier performance, and nothing heavier; lighter only when
/// today's set before it fell under its range. Never trained before: a
/// starting weight from today's warm-ups, not a progression.
SetTip? _introTip(TipContext context, int index, double? ratio) {
  final session = _sessionTip(context, index);
  if (session?.reason == TipReason.sessionDecrease) return session;
  final set = context.working[index];
  final before = _lastDoneBefore(context, index) ?? context.best(index);
  final weight = before?.weight?.toDouble();
  if (weight == null || weight <= 0) {
    return _withWarmups(context, index, null, ratio);
  }
  return context.tip(
    set,
    index,
    TipReason.intro,
    weight: weight,
    baseWeight: weight,
    baseReps: before!.reps,
  );
}

/// The Epley weight for [top] reps, at least one step and at most
/// [maxIncreaseSteps] steps over [weight].
double _increased(TipContext context, double weight, int reps, int top) {
  final step = context.grid.step;
  final increase = (epleyProjection(weight, reps, top) - weight).clamp(
    step,
    maxIncreaseSteps * step,
  );
  final heavier = context.grid.nearest(weight + increase);
  return heavier > weight ? heavier : context.grid.above(weight);
}

/// When every working set goes to failure (RIR 0) in the same rep range,
/// all of them take the heaviest weight suggested for any of them: the
/// first set is then heavy enough, and the later ones simply get fewer
/// reps.
void _syncToHeaviest(TipContext context, List<SetTip?> tips) {
  final sets = context.working;
  if (sets.length < 2 || tips.any((tip) => tip?.weight == null)) return;
  final range = sets.first.reps;
  final alike = sets.every((set) => set.rir == 0 && set.reps == range);
  if (!alike || range == null || !range.isNumeric) return;
  final heaviest = tips.map((tip) => tip!.weight!).reduce(math.max);
  for (final (index, tip) in tips.indexed) {
    if (tip!.weight! >= heaviest) continue;
    tips[index] = context.tip(
      sets[index],
      index,
      TipReason.syncedToHeaviest,
      weight: heaviest,
      baseWeight: tip.baseWeight,
      baseReps: tip.baseReps,
    );
  }
}

/// From the last working set logged today before [index]: over its range,
/// go heavier by Epley; under it, go lighter for each missing rep; inside
/// it, keep a weight that beat history, step up after hitting the top, or
/// aim for the top.
///
/// Only between sets with the same rep range: a top set says nothing
/// direct about a back-off set (the old app carried its weight over).
SetTip? _sessionTip(TipContext context, int index) {
  final previous = _lastDoneBefore(context, index);
  if (previous == null) return null;
  final set = context.working[index];
  final low = set.reps?.min;
  final top = set.reps?.max;
  if (low == null || top == null) return null;
  if (context.working[previous.index].reps != set.reps) return null;
  final grid = context.grid;
  final weight = previous.weight!.toDouble();
  final reps = previous.reps!;
  SetTip tip(TipReason reason, double to, {double? from, int? off}) =>
      context.tip(
        set,
        index,
        reason,
        weight: to,
        baseWeight: from ?? weight,
        baseReps: reps,
        repsOff: off,
      );

  if (reps > top) {
    final rir = set.rir ?? assumedRir;
    final ideal =
        epleyProjection(weight, reps, top) * (rir >= 2 ? 1 - rir * 0.025 : 1);
    final heavier = grid.nearest(ideal);
    return tip(
      TipReason.sessionIncrease,
      heavier > weight ? heavier : grid.above(weight),
      off: reps - top,
    );
  }
  if (reps < low) {
    final perRep = context.isCompound ? grid.step : grid.step / 2;
    var lighter = grid.nearest(weight - (low - reps) * perRep);
    // Half a step for one missing rep must not round back to the same
    // weight, as it did in the old app ("-0 kg").
    if (lighter >= weight) lighter = grid.below(weight) ?? weight;
    final floor = math.min(weight, grid.nearest(weight * sessionFloor));
    return tip(
      TipReason.sessionDecrease,
      math.max(lighter, floor),
      off: reps - low,
    );
  }
  final best = context.best(index)?.weight;
  if (best != null && weight > best) {
    return tip(TipReason.sessionCarry, weight, from: best.toDouble());
  }
  if (reps == top) return tip(TipReason.sessionTopHit, grid.above(weight));
  return context.tip(
    set,
    index,
    TipReason.aimHigher,
    weight: weight,
    repsMin: top,
    repsMax: top,
    baseWeight: weight,
    baseReps: reps,
  );
}

LoggedSet? _lastDoneBefore(TipContext context, int index) {
  for (var i = index - 1; i >= 0; i--) {
    final done = context.done(SetType.working, i);
    if (done != null && (done.reps ?? 0) > 0) return done;
  }
  return null;
}

/// Brings today's warm-ups into a tip from history. [ratio] is how much
/// heavier or lighter than suggested the lifter warmed up
/// ([warmupRatio]); `null` leaves [tip] as it is.
SetTip? _withWarmups(
  TipContext context,
  int index,
  SetTip? tip,
  double? ratio,
) {
  if (ratio == null) return tip;
  final set = context.working[index];
  final grid = context.grid;
  final best = context.best(index)?.weight?.toDouble();
  SetTip scaled(TipReason reason, double weight) => context.tip(
    set,
    index,
    reason,
    weight: weight,
    baseWeight: best,
    baseReps: tip?.baseReps,
    factor: ratio,
  );

  final reason = tip?.reason;
  if (reason != null && reason != TipReason.aimHigher) {
    // History already changes the weight; the warm-ups only count when
    // they ask for an even bigger increase.
    final raises = reason != TipReason.historyDecrease && best != null;
    final heavier = raises ? grid.nearest(best * ratio) : null;
    return heavier != null && heavier > tip!.weight!
        ? scaled(TipReason.warmupIncrease, heavier)
        : tip;
  }
  if (best == null) {
    if (index > 0) return tip;
    return scaled(
      TipReason.warmupBased,
      grid.nearest(context.projectedWeight! * ratio),
    );
  }
  var weight = grid.nearest(best * ratio);
  if ((set.rir ?? assumedRir) == 2) {
    weight = grid.nearest(best + (weight - best) * 0.9);
  }
  final change = weight - best;
  if (change.abs() / best <= 0.05) return tip;
  return scaled(
    change > 0 ? TipReason.warmupIncrease : TipReason.warmupDecrease,
    weight,
  );
}
