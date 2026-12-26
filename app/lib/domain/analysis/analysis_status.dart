/// How a check of a plan came out, from best to worst.
enum CheckStatus {
  /// What the plan does is what its goal asks for.
  onTarget,

  /// Fine to train, but something could be better.
  worthALook,

  /// Likely to cost the lifter results until it changes.
  holdingBack;

  /// The worse of this and [other].
  CheckStatus worst(CheckStatus other) => other.index > index ? other : this;
}

/// The worst of [statuses]; [CheckStatus.onTarget] for none.
CheckStatus worstOf(Iterable<CheckStatus> statuses) =>
    statuses.fold(CheckStatus.onTarget, (worst, s) => worst.worst(s));

/// What a plan is checked for. Each check gives one or more findings, one
/// per muscle, pattern, day or lift it looks at.
enum CheckKind {
  /// The main lifts of a strength plan: their sets and days a week. First,
  /// so that a strength goal sees them ahead of muscle volume.
  keyLift,

  /// Weekly work sets of a muscle against its band.
  muscleVolume,

  /// On how many days a week a muscle is trained.
  muscleFrequency,

  /// Squat, hinge, push and pull, horizontal and vertical.
  movementPatterns,

  /// Pushing against pulling sets; a guideline.
  pushPullBalance,

  /// Knee-dominant against hip-dominant leg sets; a guideline.
  quadHingeBalance,

  /// How the working sets spread over heavy, moderate and light reps.
  repRangeMix,

  /// One muscle trained hard on two days in a row.
  backToBack,

  /// Sets for one muscle in a single session.
  sessionMuscleSets,

  /// Work sets in a session.
  sessionWorkload,

  /// Estimated minutes of a session against the lifter's time.
  sessionTime,

  /// Whether the weeks of a program ask for more over time.
  progression,

  /// Whether a long program has lighter weeks, and they are lighter.
  deload,

  /// Whether the program sets an effort target (RIR) anywhere.
  effortTargets;

  /// A check without a research standard: its range is a guideline and
  /// it never says a plan is holding the lifter back.
  bool get isGuideline => this == pushPullBalance || this == quadHingeBalance;

  /// A check that needs a whole week (or a program) to mean anything.
  bool get needsWeek => switch (this) {
    sessionMuscleSets || sessionWorkload || sessionTime => false,
    _ => true,
  };
}

/// A target range; either end may be open.
class Band {
  const Band(this.min, this.max);

  const Band.atLeast(double this.min) : max = null;

  const Band.atMost(double this.max) : min = null;

  final double? min;
  final double? max;

  bool contains(double value) =>
      (min == null || value >= min!) && (max == null || value <= max!);

  bool isBelow(double value) => min != null && value < min!;

  bool isAbove(double value) => max != null && value > max!;

  @override
  bool operator ==(Object other) =>
      other is Band && other.min == min && other.max == max;

  @override
  int get hashCode => Object.hash(min, max);

  @override
  String toString() => '${min ?? ''}-${max ?? ''}';
}
