import '../generator/workout_focus.dart';
import '../library/muscles.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/routine.dart';

/// What a strength session tires, as far as the week is concerned: the
/// big regions it trains and whether the legs carry much of it.
class StrengthLoad {
  const StrengthLoad(this.regions, {this.legHeavy = false});

  /// Nothing known: a session that clashes with nothing.
  static const none = StrengthLoad({});

  final Set<MuscleRegion> regions;
  final bool legHeavy;

  /// Whether two sessions on days in a row would work the same big
  /// muscles. Arms and core are left out: push and pull both use the arms,
  /// and that is fine on days in a row.
  bool clashesWith(StrengthLoad other) =>
      regions.any((r) => majorRegions.contains(r) && other.regions.contains(r));
}

/// The regions whose muscles need a day between hard sessions.
const majorRegions = {
  MuscleRegion.chest,
  MuscleRegion.back,
  MuscleRegion.shoulders,
  MuscleRegion.legs,
};

/// What a session of [focus] trains.
StrengthLoad loadOfFocus(WorkoutFocus focus) => switch (focus) {
  WorkoutFocus.fullBody || WorkoutFocus.auto => const StrengthLoad({
    MuscleRegion.chest,
    MuscleRegion.back,
    MuscleRegion.shoulders,
    MuscleRegion.arms,
    MuscleRegion.core,
    MuscleRegion.legs,
  }, legHeavy: true),
  WorkoutFocus.upper => const StrengthLoad({
    MuscleRegion.chest,
    MuscleRegion.back,
    MuscleRegion.shoulders,
    MuscleRegion.arms,
  }),
  WorkoutFocus.lower || WorkoutFocus.legs => const StrengthLoad({
    MuscleRegion.legs,
    MuscleRegion.core,
  }, legHeavy: true),
  WorkoutFocus.push => const StrengthLoad({
    MuscleRegion.chest,
    MuscleRegion.shoulders,
    MuscleRegion.arms,
  }),
  WorkoutFocus.pull => const StrengthLoad({
    MuscleRegion.back,
    MuscleRegion.arms,
  }),
};

/// A region counts for a session from this share of its working sets.
const _regionShare = 0.2;

/// The legs make a session leg-heavy from this share of its sets.
const legHeavyShare = 0.35;

/// What [routine] trains, by the primary muscles of its exercises,
/// counted in working sets. An exercise [exercises] does not know counts
/// for nothing.
StrengthLoad loadOfRoutine(Routine routine, Map<String, Exercise> exercises) {
  final sets = <MuscleRegion, double>{};
  var total = 0.0;
  for (final slot in routine.slots) {
    final muscles = exercises[slot.exerciseId]?.primaryMuscles ?? const [];
    if (muscles.isEmpty) continue;
    final working = slot.sets.where((s) => s.type != SetType.warmup).length;
    if (working == 0) continue;
    for (final muscle in muscles) {
      final region = muscleRegionOf(muscle);
      if (region == MuscleRegion.cardio || region == MuscleRegion.other) {
        continue;
      }
      sets[region] = (sets[region] ?? 0) + working / muscles.length;
    }
    total += working;
  }
  if (total == 0) return StrengthLoad.none;
  return StrengthLoad({
    for (final MapEntry(:key, :value) in sets.entries)
      if (value / total >= _regionShare) key,
  }, legHeavy: (sets[MuscleRegion.legs] ?? 0) / total >= legHeavyShare);
}

/// The focus a session that trains [load] reads as, for its label.
WorkoutFocus focusOfLoad(StrengthLoad load) {
  final legs = load.regions.contains(MuscleRegion.legs);
  final upper = load.regions.any(
    (r) =>
        r == MuscleRegion.chest ||
        r == MuscleRegion.back ||
        r == MuscleRegion.shoulders,
  );
  if (legs && upper) return WorkoutFocus.fullBody;
  if (legs) return WorkoutFocus.lower;
  final push =
      load.regions.contains(MuscleRegion.chest) ||
      load.regions.contains(MuscleRegion.shoulders);
  final pull = load.regions.contains(MuscleRegion.back);
  if (push && !pull) return WorkoutFocus.push;
  if (pull && !push) return WorkoutFocus.pull;
  return WorkoutFocus.upper;
}
