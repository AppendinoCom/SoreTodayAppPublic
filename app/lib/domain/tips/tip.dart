import '../model/planned_set.dart';
import '../model/week_kind.dart';
import '../progression/rule_step.dart';

/// Why a set is suggested the way it is. The UI turns each into a text
/// (and a colour); the numbers for that text are on the [SetTip].
enum TipReason {
  /// A warm-up set: a share ([SetTip.factor]) of the first working weight.
  warmup,

  /// A warm-up set as the lifter did it last time at this position: their
  /// reps, and their weight moved in proportion to the change of the
  /// working weight ([SetTip.baseWeight] and [SetTip.baseReps] were done
  /// then; [SetTip.factor] is the working weight's change).
  warmupHistory,

  /// A warm-up set rescaled because an earlier warm-up of today was more
  /// than 10 % off its tip.
  warmupAdjusted,

  /// Last time the top of the rep range was reached: go heavier.
  historyIncrease,

  /// Last time the reps fell under the range: go lighter.
  historyDecrease,

  /// Last time (or in the previous set today) the reps were inside the
  /// range: same weight, aim for the top ([SetTip.baseReps] were done).
  aimHigher,

  /// Every working set goes to failure in the same rep range, so all of
  /// them take the heaviest suggested weight.
  syncedToHeaviest,

  /// The previous working set today went over its range
  /// ([SetTip.repsOff] reps over): go heavier.
  sessionIncrease,

  /// The previous working set today hit the top of its range exactly:
  /// one step heavier.
  sessionTopHit,

  /// The previous working set today was done heavier than this set's best
  /// and stayed in its range: keep that weight.
  sessionCarry,

  /// The previous working set today fell under its range
  /// ([SetTip.repsOff] is negative): go lighter.
  sessionDecrease,

  /// Today's warm-ups went more than 10 % heavier than their tips
  /// ([SetTip.factor] is the ratio): go heavier.
  warmupIncrease,

  /// Today's warm-ups went more than 10 % lighter than their tips.
  warmupDecrease,

  /// The set has no history of its own; the weight comes from today's
  /// warm-ups.
  warmupBased,

  /// A deload set: a share ([SetTip.factor]) of the usual weight.
  deload,

  /// First training after a break: repeat the last weight, no increase.
  afterBreak,

  /// A set of an intro week: the weight of before, no increase.
  intro,

  /// A set extension (drop set, partials, hold, myo-reps): its weight
  /// follows the working set before it ([SetTip.factor] of it).
  derived,

  /// What the exercise's progression rule asks for ([SetTip.rule] says
  /// what it concluded and why).
  rule,

  /// Kept at last time's weight (reps, time) for the day's Readiness: the
  /// history or the rule would have raised it (*kept for Readiness*).
  readinessHold,

  /// A working set without a target RIR on a lighter Readiness day: about
  /// 95 % of last time's weight ([SetTip.factor] of it, *lighter today*).
  readinessLighter,

  /// The plan gives the load as a percentage ([SetTip.percent]) of the
  /// lifter's one-rep max ([SetTip.oneRepMax]).
  percent,
}

/// The suggestion for one planned set. Weights are kilograms.
class SetTip {
  const SetTip({
    required this.type,
    required this.index,
    required this.reason,
    this.weight,
    this.repsMin,
    this.repsMax,
    this.rir,
    this.baseWeight,
    this.baseReps,
    this.repsOff,
    this.factor,
    this.seconds,
    this.orMore = false,
    this.rule,
    this.percent,
    this.oneRepMax,
  });

  final SetType type;

  /// Position among the sets of the same [type] of the slot, from 0.
  final int index;
  final TipReason reason;

  /// The weight to use.
  final double? weight;

  /// The reps to aim for; both the same for a single number.
  final int? repsMin;
  final int? repsMax;

  /// The reps in reserve to stop at.
  final num? rir;

  /// The weight the tip starts from: the best earlier one, the previous
  /// set's of today, or the working set's for a set extension.
  final double? baseWeight;

  /// The reps done at [baseWeight].
  final int? baseReps;

  /// How far [baseReps] were outside the range: reps over its top
  /// (positive) or under its bottom (negative).
  final int? repsOff;

  /// The multiplier behind [weight]: the share of the working weight for a
  /// warm-up, a deload or a set extension, the done-to-suggested ratio for
  /// a tip that follows today's warm-ups.
  final double? factor;

  /// The time to hold, for an exercise logged by time.
  final int? seconds;

  /// The reps are a minimum: as many as possible (Greyskull's last set).
  final bool orMore;

  /// The progression rule behind a [TipReason.rule] tip, or behind an
  /// [TipReason.afterBreak] tip that holds back the rule's increase.
  final RuleStep? rule;

  /// The planned percentage behind [weight] and the one-rep max it was
  /// counted from, in kilograms.
  final PercentTarget? percent;
  final double? oneRepMax;

  /// [weight] minus [baseWeight]: "+2.5 kg".
  double? get change =>
      weight == null || baseWeight == null ? null : weight! - baseWeight!;

  @override
  String toString() =>
      'SetTip(${type.name} $index, ${reason.name}, $weight kg, '
      '$repsMin-$repsMax reps)';
}

/// The suggestions for a slot: one per planned set, and what to tell the
/// lifter about the day as a whole.
class SlotTips {
  const SlotTips({
    this.sets = const [],
    this.deloadRir,
    this.easyWeek,
    this.breakDays,
    this.isCompound = false,
  });

  /// No tips: switched off, or a slot that is not logged as weight x reps.
  static const none = SlotTips();

  /// One entry per planned set, in plan order; `null` where nothing can be
  /// suggested (no history yet).
  final List<SetTip?> sets;

  /// The highest target RIR of the working sets in an easy week (see
  /// [easyWeek]), when the plan sets one: "Deload · RIR n or more".
  final num? deloadRir;

  /// The week is a deload (marked one, or lighter than the week before
  /// when never marked) or an intro week: the banner says which, and that
  /// the effort target is a limit, not a goal.
  final WeekKind? easyWeek;

  /// Days since the lifter last trained, when it is a break (more than
  /// 10): "Break detected, don't increase yet".
  final int? breakDays;

  /// Whether the slot counted as a compound lift (see `isCompoundSlot`).
  final bool isCompound;

  /// The tip of the set at [index] among the sets of [type].
  SetTip? of(SetType type, int index) {
    for (final tip in sets) {
      if (tip != null && tip.type == type && tip.index == index) return tip;
    }
    return null;
  }
}
