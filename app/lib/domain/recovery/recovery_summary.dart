import '../library/muscles.dart';
import 'recovery.dart';

/// From this freshness on a muscle counts as ready to train.
const readyFreshness = 0.9;

/// The parts of the body the recovery map follows, head to toe.
const recoveryRegions = [
  MuscleRegion.chest,
  MuscleRegion.back,
  MuscleRegion.shoulders,
  MuscleRegion.arms,
  MuscleRegion.core,
  MuscleRegion.legs,
];

/// The muscles that still recover, the most tired first.
List<MuscleRecovery> tiredMuscles(RecoveryState state, {int? limit}) {
  final tired = [
    for (final muscle in state.muscles)
      if (muscle.freshness < readyFreshness) muscle,
  ]..sort((a, b) => a.freshness.compareTo(b.freshness));
  return limit == null ? tired : tired.take(limit).toList();
}

/// The parts of the body that are ready to train, head to toe: those
/// with no muscle still recovering.
List<MuscleRegion> readyRegions(RecoveryState state) => [
  for (final region in recoveryRegions)
    if (musclesOfRegion(
      state,
      region,
    ).every((muscle) => muscle.freshness >= readyFreshness))
      region,
];

/// The muscles of [region] as [state] has them, head to toe.
List<MuscleRecovery> musclesOfRegion(
  RecoveryState state,
  MuscleRegion region,
) => [
  for (final muscle in state.muscles)
    if (muscleRegionOf(muscle.muscle) == region) muscle,
];
