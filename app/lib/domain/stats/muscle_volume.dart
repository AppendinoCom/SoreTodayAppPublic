import '../library/muscles.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/workout.dart';
import '../recovery/muscle_load.dart';
import 'training_sets.dart';
import 'volume_period.dart';

/// How much of a set a secondary muscle of an exercise gets: the same
/// share recovery takes ([secondaryShare]).
const secondaryVolumeShare = secondaryShare;

/// How much of one set [set] is for muscle volume: a working set counts
/// whole, whether or not it went to failure; a set that continues the one
/// before it (a drop, partials, a hold, a myo-rep, another extension)
/// counts half; a warm-up, a set with nothing logged and a set that
/// covered a distance (a run is no set for a muscle) count nothing.
double setCredit(LoggedSet set) {
  if (!isWorkSet(set) || set.meters != null) return 0;
  return switch (set.type) {
    SetType.warmup => 0,
    SetType.working => 1,
    SetType.drop ||
    SetType.partial ||
    SetType.hold ||
    SetType.myoRep ||
    SetType.extension => 0.5,
  };
}

/// The muscles of the figure a set of [exercise] counts for and how much:
/// a primary muscle the whole set, a secondary one [secondaryVolumeShare]
/// of it. A region's name (`Back`, `Legs`) or `Full Body` spreads over its
/// muscles as recovery spreads it; a muscle named twice keeps the larger
/// share; cardio and names the vocabulary does not know count nothing.
Map<String, double> volumeShares(Exercise exercise) => exerciseShares(exercise);

/// The credited sets of one exercise in one workout; the unit the muscle
/// volume is summed from.
class VolumeEntry {
  const VolumeEntry({
    required this.workoutId,
    required this.startedAt,
    required this.exerciseId,
    required this.sets,
  });

  final String workoutId;
  final DateTime startedAt;
  final String exerciseId;

  /// Sum of [setCredit] over its sets; more than 0.
  final double sets;
}

/// The training log boiled down for muscle volume once, oldest first, so
/// that any period is a quick look-up.
class VolumeIndex {
  VolumeIndex._(this.entries);

  factory VolumeIndex.of(Iterable<Workout> workouts) {
    final entries = <VolumeEntry>[
      for (final workout in workouts)
        for (final exercise in workout.exercises)
          if (_credit(exercise) case final sets when sets > 0)
            VolumeEntry(
              workoutId: workout.id,
              startedAt: workout.startedAt,
              exerciseId: exercise.exerciseId,
              sets: sets,
            ),
    ]..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    return VolumeIndex._(entries);
  }

  final List<VolumeEntry> entries;

  /// The entries of workouts started in [period], oldest first.
  Iterable<VolumeEntry> within(VolumePeriod period) sync* {
    for (var i = _firstAtOrAfter(period.from); i < entries.length; i++) {
      final entry = entries[i];
      if (!entry.startedAt.isBefore(period.to)) return;
      yield entry;
    }
  }

  int _firstAtOrAfter(DateTime moment) {
    var low = 0, high = entries.length;
    while (low < high) {
      final mid = (low + high) ~/ 2;
      if (entries[mid].startedAt.isBefore(moment)) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    return low;
  }

  static double _credit(WorkoutExercise exercise) =>
      exercise.sets.fold(0, (sum, set) => sum + setCredit(set));
}

/// Sets per muscle of the figure in one period.
class MuscleVolume {
  const MuscleVolume({required this.period, required this.sets});

  final VolumePeriod period;

  /// Credited sets in the whole period, by muscle; only muscles with some.
  final Map<String, double> sets;

  /// Sets of [muscle] per week of the period.
  double perWeek(String muscle) => (sets[muscle] ?? 0) / period.weeks;

  /// The muscles with sets, most first, then by name.
  List<String> get ranked => sets.keys.toList()
    ..sort((a, b) {
      final bySets = sets[b]!.compareTo(sets[a]!);
      return bySets != 0 ? bySets : a.compareTo(b);
    });
}

/// The muscle volume of [period] from [index], each exercise with the
/// muscles [exercises] gives it now: changing an exercise's muscles moves
/// its past sets with it. Exercises not in [exercises] count nothing.
MuscleVolume muscleVolumeOf(
  VolumeIndex index,
  Map<String, Exercise> exercises,
  VolumePeriod period,
) {
  final shares = <String, Map<String, double>>{};
  final sets = <String, double>{};
  for (final entry in index.within(period)) {
    final exercise = exercises[entry.exerciseId];
    if (exercise == null) continue;
    final of = shares[entry.exerciseId] ??= volumeShares(exercise);
    for (final MapEntry(key: muscle, value: share) in of.entries) {
      sets[muscle] = (sets[muscle] ?? 0) + entry.sets * share;
    }
  }
  return MuscleVolume(period: period, sets: sets);
}

/// One exercise of one workout that fed a muscle, and with how many sets.
class MuscleSource {
  const MuscleSource({required this.entry, required this.sets});

  final VolumeEntry entry;

  /// What it gave the muscle: its sets times the muscle's share.
  final double sets;
}

/// What fed [muscle] in [period], newest first.
List<MuscleSource> sourcesOf(
  String muscle,
  VolumeIndex index,
  Map<String, Exercise> exercises,
  VolumePeriod period,
) {
  final name = canonicalMuscle(muscle);
  final sources = <MuscleSource>[];
  for (final entry in index.within(period)) {
    final exercise = exercises[entry.exerciseId];
    final share = exercise == null ? null : volumeShares(exercise)[name];
    if (share == null || share <= 0) continue;
    sources.add(MuscleSource(entry: entry, sets: entry.sets * share));
  }
  return sources.reversed.toList();
}

/// Sets a week many lifters aim for when they want a muscle to grow, for
/// the muscles a lifter usually trains on purpose; `null` for the small
/// ones mostly worked along the way. Guidance, not a target.
(int, int)? usualWeeklySets(String muscle) => switch (canonicalMuscle(muscle)) {
  Muscle.chest ||
  Muscle.lats ||
  Muscle.midBack ||
  Muscle.sideDelts ||
  Muscle.rearDelts ||
  Muscle.biceps ||
  Muscle.triceps ||
  Muscle.quads ||
  Muscle.hamstrings ||
  Muscle.glutes ||
  Muscle.calves ||
  Muscle.abs => (10, 20),
  _ => null,
};
