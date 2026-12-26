import 'progression_rule.dart';

/// What a progression rule concluded from the last session.
enum RuleOutcome {
  /// Every target reached: one step heavier (double progression: back to
  /// the bottom of the rep range).
  up,

  /// Greyskull: the last set made 10 reps or more, two steps heavier.
  doubleUp,

  /// Double progression: same weight, one more rep than the weakest set.
  climb,

  /// A miss: the same weight again ([RuleStep.misses] of
  /// [RuleStep.missLimit] before a reset).
  hold,

  /// Too many misses (Greyskull: one): 10 % lighter.
  reset,

  /// Without a weight (bodyweight): every set reached the target, one more
  /// rep.
  repsUp,

  /// Without a weight: not every set reached the target, the same reps.
  repsHold,

  /// Every set held for the whole time: five seconds longer.
  timeUp,

  /// A set came up short: the same time again.
  timeHold,

  /// Too many short sessions: 10 % shorter.
  timeReset;

  /// The outcome raises what the lifter does.
  bool get isIncrease =>
      this == up || this == doubleUp || this == repsUp || this == timeUp;

  /// The outcome takes something off.
  bool get isReset => this == reset || this == timeReset;
}

/// What a rule asks for in the next session, and why. Weights are
/// kilograms.
class RuleStep {
  const RuleStep({
    required this.rule,
    required this.outcome,
    this.weight,
    this.baseWeight,
    this.repsMin,
    this.repsMax,
    this.seconds,
    this.baseSeconds,
    this.reached,
    this.misses = 0,
    this.missLimit,
  });

  final ProgressionRule rule;
  final RuleOutcome outcome;

  /// The weight to use; `null` for an exercise without a weight.
  final double? weight;

  /// The weight of the last session.
  final double? baseWeight;

  /// The reps to aim for, when the rule sets them (double progression,
  /// bodyweight); `null` keeps the plan's.
  final int? repsMin;
  final int? repsMax;

  /// The time to hold, for an exercise logged by time.
  final int? seconds;

  /// The time held in the last session (its target when it was reached).
  final int? baseSeconds;

  /// The reps that earned the step: the target every set reached, or what
  /// Greyskull's last set made.
  final int? reached;

  /// Missed sessions in a row, the last one included.
  final int misses;

  /// After how many missed sessions in a row the rule resets.
  final int? missLimit;

  /// [weight] minus [baseWeight]: `2.5` for "+2.5 kg".
  double? get change =>
      weight == null || baseWeight == null ? null : weight! - baseWeight!;

  /// [seconds] minus [baseSeconds].
  int? get secondsChange =>
      seconds == null || baseSeconds == null ? null : seconds! - baseSeconds!;

  @override
  String toString() =>
      'RuleStep(${rule.name} ${outcome.name}, $weight kg, '
      '$repsMin-$repsMax reps, $seconds s, misses $misses)';
}
