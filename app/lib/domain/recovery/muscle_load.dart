import '../library/muscles.dart';
import '../model/exercise.dart';

/// How much of a set a secondary (helper) muscle of an exercise takes:
/// half. The one share for everything that counts sets per muscle: the
/// recovery model here and the muscle volume of the statistics
/// (`volumeShares`), so a muscle never reads as trained in one place and
/// rested in the other.
const secondaryShare = 0.5;

/// The muscles whose recovery is followed: every muscle of the
/// vocabulary that is one muscle group, head to toe. The names of whole
/// regions (`Back`, `Shoulders`, `Legs`), `Full Body` and `Cardio` are
/// spread over these by [muscleShares].
final recoveryMuscles = [
  for (final muscle in muscleVocabulary)
    if (!_spread.containsKey(muscle) && muscle != Muscle.cardio) muscle,
];

/// Hours a muscle needs from exhausted to fully fresh: about four days
/// for the big muscles of the legs and the lower back, three for the
/// rest of the trunk and the shoulders, two for the small ones.
int recoveryHoursOf(String muscle) => switch (canonicalMuscle(muscle)) {
  Muscle.quads ||
  Muscle.hamstrings ||
  Muscle.glutes ||
  Muscle.lowerBack => longestRecoveryHours,
  Muscle.biceps ||
  Muscle.triceps ||
  Muscle.forearms ||
  Muscle.calves ||
  Muscle.abs ||
  Muscle.obliques ||
  Muscle.serratus ||
  Muscle.neck => 48,
  _ => 72,
};

const longestRecoveryHours = 96;

/// What an exercise filed under a whole region, or under the whole body,
/// works, and how much of a set each muscle takes.
const _spread = <String, Map<String, double>>{
  Muscle.back: {
    Muscle.lats: 1,
    Muscle.midBack: 1,
    Muscle.traps: 0.5,
    Muscle.lowerBack: 0.5,
  },
  Muscle.shoulders: {
    Muscle.frontDelts: 1,
    Muscle.sideDelts: 1,
    Muscle.rearDelts: 0.5,
  },
  Muscle.legs: {
    Muscle.quads: 1,
    Muscle.hamstrings: 1,
    Muscle.glutes: 1,
    Muscle.calves: 0.5,
    Muscle.adductors: 0.5,
  },
  Muscle.fullBody: {
    Muscle.quads: 0.5,
    Muscle.hamstrings: 0.5,
    Muscle.glutes: 0.5,
    Muscle.chest: 0.5,
    Muscle.lats: 0.5,
    Muscle.midBack: 0.5,
    Muscle.frontDelts: 0.5,
    Muscle.sideDelts: 0.5,
    Muscle.abs: 0.5,
  },
};

/// The followed muscles a muscle name stands for, each with the share of
/// a set it takes: itself for a single muscle, the muscles of the region
/// for a region's name, nothing for cardio and for a name the vocabulary
/// does not know.
Map<String, double> muscleShares(String muscle) {
  final name = canonicalMuscle(muscle);
  final spread = _spread[name];
  if (spread != null) return spread;
  return recoveryMuscles.contains(name) ? {name: 1} : const {};
}

/// How much of each set of [exercise] every followed muscle takes: its
/// primary muscles fully, its secondary ones [secondaryShare] of it.
Map<String, double> exerciseShares(Exercise exercise) {
  final shares = <String, double>{};
  void add(Iterable<String> muscles, double factor) {
    for (final muscle in muscles) {
      for (final MapEntry(key: name, value: share) in muscleShares(
        muscle,
      ).entries) {
        final taken = share * factor;
        if (taken > (shares[name] ?? 0)) shares[name] = taken;
      }
    }
  }

  add(exercise.primaryMuscles, 1);
  add(exercise.secondaryMuscles, secondaryShare);
  return shares;
}
