import '../library/exercise_rank.dart';
import '../library/library_seed.dart';
import '../library/movement.dart';
import '../library/muscles.dart';
import '../model/exercise.dart';
import 'gym.dart';
import 'gym_fit.dart';

/// Whether [a] and [b] share a primary muscle; a name of a whole region
/// (`Back`) shares with every muscle of it.
bool sharesPrimaryMuscle(Exercise a, Exercise b) => a.primaryMuscles.any(
  (mine) => b.primaryMuscles.any(
    (theirs) => muscleMatches(mine, theirs) || muscleMatches(theirs, mine),
  ),
);

/// Movements that train the same muscles on different equipment, so one
/// stands in for the other when that equipment cannot be had.
const _sisters = [
  {MovementFamily.pulldown, MovementFamily.pullUp},
  {MovementFamily.horizontalPress, MovementFamily.dip},
  {MovementFamily.squat, MovementFamily.lunge},
  {MovementFamily.hinge, MovementFamily.bridge},
];

bool _areSisters(MovementFamily a, MovementFamily b) =>
    _sisters.any((pair) => pair.contains(a) && pair.contains(b));

/// The exercises of [catalogue] that can stand in for [original], best
/// first: the same primary muscle, and with a [gym] only what its
/// equipment is known to allow. Exercises of the same movement family
/// lead, then those loaded the same way, then those the lifter has
/// [trained]; among equals the plainer exercise wins. Deleted exercises
/// and the library twin of a program's exercise are left out.
///
/// With [onOtherEquipment] the lifter looks for another way because the
/// equipment of [original] is not free: a sister movement (a pull-up for a
/// pulldown) counts as the same one, and being loaded the same way counts
/// for nothing. What is not free has to be left out of [gym].
List<Exercise> rankSubstitutes(
  Exercise original,
  Iterable<Exercise> catalogue, {
  Gym? gym,
  Set<String> trained = const {},
  Set<String> except = const {},
  bool onOtherEquipment = false,
  int? limit,
}) {
  final family = movementOf(original);
  final equipmentClass = equipmentClassOf(original);
  final wantsStrength = isStrengthExercise(original);
  final ranked = <(double, Exercise)>[];
  for (final candidate in browsableExercises(catalogue, used: trained)) {
    if (candidate.id == original.id || except.contains(candidate.id)) continue;
    if (!sharesPrimaryMuscle(original, candidate)) continue;
    if (gym != null && gymFitOf(candidate, gym) != GymFit.possible) continue;
    if (wantsStrength && !isStrengthExercise(candidate)) continue;
    var score = stapleScore(candidate);
    final its = movementOf(candidate);
    if (family != MovementFamily.other &&
        (its == family || onOtherEquipment && _areSisters(its, family))) {
      score += 4;
    }
    if (!onOtherEquipment &&
        equipmentClass != null &&
        equipmentClassOf(candidate) == equipmentClass) {
      score += 1;
    }
    if (trained.contains(candidate.id)) score += 2;
    ranked.add((score, candidate));
  }
  ranked.sort((a, b) {
    final byScore = b.$1.compareTo(a.$1);
    return byScore != 0 ? byScore : a.$2.name.compareTo(b.$2.name);
  });
  final best = [for (final (_, exercise) in ranked) exercise];
  return limit == null ? best : best.take(limit).toList();
}
