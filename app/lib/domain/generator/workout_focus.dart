import '../library/movement.dart';
import '../library/muscles.dart';

/// What a generated workout is about.
enum WorkoutFocus {
  /// Whatever is freshest.
  auto,
  fullBody,
  upper,
  lower,
  push,
  pull,
  legs,
}

/// One exercise a focus asks for: a muscle and the kind of movement.
class FocusNeed {
  const FocusNeed(this.muscles, this.families);

  /// The muscles that would do, the preferred one first; the freshest is
  /// trained.
  final List<String> muscles;

  /// The movement families that would do; with none, any.
  final Set<MovementFamily> families;

  bool get isCompound => families.any((family) => family.isCompound);
}

const _press = {MovementFamily.horizontalPress};
const _overhead = {MovementFamily.overheadPress};
const _vertical = {MovementFamily.pullUp, MovementFamily.pulldown};
const _row = {MovementFamily.row};
const _squat = {MovementFamily.squat};
const _hinge = {MovementFamily.hinge};
const _curl = {MovementFamily.curl};
const _extension = {MovementFamily.tricepsExtension};
const _lateral = {MovementFamily.lateralRaise};
const _rear = {MovementFamily.rearFly};
const _calf = {MovementFamily.calfRaise};
const _core = {MovementFamily.core};

/// What each focus asks for, the most important first: with little time
/// only the first few are trained.
const focusNeeds = <WorkoutFocus, List<FocusNeed>>{
  WorkoutFocus.fullBody: [
    FocusNeed([Muscle.quads], _squat),
    FocusNeed([Muscle.chest], _press),
    FocusNeed([Muscle.lats, Muscle.midBack], {..._vertical, ..._row}),
    FocusNeed([Muscle.hamstrings, Muscle.glutes], _hinge),
    FocusNeed([Muscle.shoulders], _overhead),
    FocusNeed([Muscle.abs], _core),
    FocusNeed([Muscle.biceps], _curl),
    FocusNeed([Muscle.triceps], _extension),
    FocusNeed([Muscle.calves], _calf),
  ],
  WorkoutFocus.upper: [
    FocusNeed([Muscle.chest], _press),
    FocusNeed([Muscle.lats], _vertical),
    FocusNeed([Muscle.shoulders], _overhead),
    FocusNeed([Muscle.midBack], _row),
    FocusNeed([Muscle.biceps], _curl),
    FocusNeed([Muscle.triceps], _extension),
    FocusNeed([Muscle.sideDelts], _lateral),
    FocusNeed([Muscle.rearDelts], _rear),
    FocusNeed([Muscle.chest], {MovementFamily.fly}),
  ],
  WorkoutFocus.lower: [
    FocusNeed([Muscle.quads], _squat),
    FocusNeed([Muscle.hamstrings, Muscle.glutes], _hinge),
    FocusNeed([Muscle.quads], {MovementFamily.lunge, MovementFamily.squat}),
    FocusNeed([Muscle.hamstrings], {MovementFamily.legCurl}),
    FocusNeed([Muscle.calves], _calf),
    FocusNeed([Muscle.abs], _core),
    FocusNeed([Muscle.glutes], {MovementFamily.bridge, MovementFamily.hinge}),
    FocusNeed([Muscle.quads], {MovementFamily.legExtension}),
    FocusNeed([Muscle.obliques, Muscle.lowerBack], {}),
  ],
  WorkoutFocus.push: [
    FocusNeed([Muscle.chest], _press),
    FocusNeed([Muscle.shoulders], _overhead),
    FocusNeed([Muscle.triceps], _extension),
    FocusNeed([Muscle.sideDelts], _lateral),
    FocusNeed([Muscle.chest], {MovementFamily.fly, MovementFamily.dip}),
    FocusNeed([Muscle.triceps], {MovementFamily.dip, ..._press, ..._extension}),
    FocusNeed([Muscle.chest], _press),
    FocusNeed([Muscle.frontDelts], {MovementFamily.frontRaise}),
  ],
  WorkoutFocus.pull: [
    FocusNeed([Muscle.lats], _vertical),
    FocusNeed([Muscle.midBack], _row),
    FocusNeed([Muscle.biceps], _curl),
    FocusNeed([Muscle.rearDelts], _rear),
    FocusNeed(
      [Muscle.lats, Muscle.midBack],
      {..._row, ..._vertical, MovementFamily.pullover},
    ),
    FocusNeed([Muscle.traps], {MovementFamily.shrug}),
    FocusNeed([Muscle.biceps], _curl),
    FocusNeed([Muscle.forearms], {MovementFamily.forearm}),
  ],
  WorkoutFocus.legs: [
    FocusNeed([Muscle.quads], _squat),
    FocusNeed([Muscle.hamstrings, Muscle.glutes], _hinge),
    FocusNeed([Muscle.quads], {MovementFamily.lunge, MovementFamily.squat}),
    FocusNeed([Muscle.hamstrings], {MovementFamily.legCurl}),
    FocusNeed([Muscle.calves], _calf),
    FocusNeed([Muscle.quads], {MovementFamily.legExtension}),
    FocusNeed([Muscle.glutes], {MovementFamily.bridge, MovementFamily.hinge}),
    FocusNeed(
      [Muscle.adductors, Muscle.abductors],
      {MovementFamily.hipIsolation},
    ),
  ],
};

/// The focuses `auto` chooses among; of equally fresh ones the earlier
/// wins, so a lifter with nothing in the log gets the whole body.
const _autoChoices = [
  WorkoutFocus.fullBody,
  WorkoutFocus.push,
  WorkoutFocus.pull,
  WorkoutFocus.legs,
  WorkoutFocus.upper,
  WorkoutFocus.lower,
];

/// How many of a focus's needs count when its freshness is judged.
const _judged = 5;

/// How fresh the muscles of [focus] are, from 0 to 1: the mean over its
/// first needs, the earlier ones weighing more. [freshnessOf] gives the
/// freshness of a muscle.
double focusFreshness(
  WorkoutFocus focus,
  double Function(String muscle) freshnessOf,
) {
  final needs = focusNeeds[focus]!.take(_judged).toList();
  var sum = 0.0, weights = 0.0;
  for (final (index, need) in needs.indexed) {
    final weight = (needs.length - index).toDouble();
    sum +=
        weight * need.muscles.map(freshnessOf).reduce((a, b) => a > b ? a : b);
    weights += weight;
  }
  return sum / weights;
}

/// The focus whose muscles are freshest; one has to be clearly fresher
/// than an earlier choice to be taken instead.
WorkoutFocus freshestFocus(double Function(String muscle) freshnessOf) {
  var best = _autoChoices.first;
  var bestScore = focusFreshness(best, freshnessOf);
  for (final focus in _autoChoices.skip(1)) {
    final score = focusFreshness(focus, freshnessOf);
    if (score > bestScore + 0.02) {
      best = focus;
      bestScore = score;
    }
  }
  return best;
}
