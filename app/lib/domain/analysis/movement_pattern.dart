import '../library/movement.dart';

/// The basic movements a well-rounded plan covers.
enum MovementPattern {
  /// Squats, leg presses and lunges: knee-dominant leg work.
  squat,

  /// Deadlifts, hip thrusts, back extensions: hip-dominant work.
  hinge,

  /// Bench and chest presses, push-ups, dips.
  horizontalPush,

  /// Overhead and shoulder presses.
  verticalPush,

  /// Rows.
  horizontalPull,

  /// Pull-ups, chin-ups and pulldowns.
  verticalPull,
}

/// The pattern [family] belongs to; `null` for an accessory movement.
MovementPattern? patternOf(MovementFamily family) => switch (family) {
  MovementFamily.squat || MovementFamily.lunge => MovementPattern.squat,
  MovementFamily.hinge || MovementFamily.bridge => MovementPattern.hinge,
  MovementFamily.horizontalPress ||
  MovementFamily.dip => MovementPattern.horizontalPush,
  MovementFamily.overheadPress => MovementPattern.verticalPush,
  MovementFamily.row => MovementPattern.horizontalPull,
  MovementFamily.pullUp ||
  MovementFamily.pulldown => MovementPattern.verticalPull,
  _ => null,
};

/// The two sides a balance check weighs.
enum BalanceSide { push, pull, quad, hinge }

/// The side of the push to pull balance [family] counts for; `null` for
/// neither. Arm work is left out: curls and pushdowns balance each other.
BalanceSide? pushPullSideOf(MovementFamily family) => switch (family) {
  MovementFamily.horizontalPress ||
  MovementFamily.overheadPress ||
  MovementFamily.dip ||
  MovementFamily.fly => BalanceSide.push,
  MovementFamily.row ||
  MovementFamily.pullUp ||
  MovementFamily.pulldown ||
  MovementFamily.pullover ||
  MovementFamily.rearFly => BalanceSide.pull,
  _ => null,
};

/// The side of the quad to hinge balance [family] counts for; `null` for
/// neither.
BalanceSide? quadHingeSideOf(MovementFamily family) => switch (family) {
  MovementFamily.squat ||
  MovementFamily.lunge ||
  MovementFamily.legExtension => BalanceSide.quad,
  MovementFamily.hinge ||
  MovementFamily.bridge ||
  MovementFamily.legCurl => BalanceSide.hinge,
  _ => null,
};

/// The main lifts a strength plan is graded on, by the family that
/// stands for each.
enum KeyLift {
  squat(MovementFamily.squat),
  benchPress(MovementFamily.horizontalPress),
  deadlift(MovementFamily.hinge),
  overheadPress(MovementFamily.overheadPress);

  const KeyLift(this.family);

  final MovementFamily family;
}
