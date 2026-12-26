import '../model/planned_set.dart';
import '../model/workout.dart';
import '../model/workout_time.dart';

/// Whether a set counts as training work: everything but a warm-up, and
/// only once something was done in it. A time counts on its own only for a
/// set that is not a static hold (a hold extends the set before it).
bool isWorkSet(LoggedSet set) => set.type != SetType.warmup && _isDone(set);

/// A warm-up something was done in. It is shown where a workout holds
/// nothing else, never counted into work, volume or records.
bool isDoneWarmup(LoggedSet set) => set.type == SetType.warmup && _isDone(set);

bool _isDone(LoggedSet set) =>
    set.reps != null ||
    set.weight != null ||
    set.weightText != null ||
    set.meters != null ||
    (set.seconds != null && set.type != SetType.hold);

/// Weight times repetitions; a set without a weight or reps moves nothing.
double setVolume(LoggedSet set) {
  final weight = set.weight, reps = set.reps;
  if (weight == null || reps == null || weight <= 0 || reps <= 0) return 0;
  return weight.toDouble() * reps;
}

/// Volume of the work sets of [sets], in the unit the weights are in.
double volumeOf(Iterable<LoggedSet> sets) =>
    sets.where(isWorkSet).fold(0, (sum, set) => sum + setVolume(set));

int workSetCount(Iterable<LoggedSet> sets) => sets.where(isWorkSet).length;

/// What one workout amounts to.
class WorkoutTotals {
  const WorkoutTotals({
    required this.sets,
    required this.volume,
    required this.exercises,
    this.warmupSets = 0,
    this.duration,
  });

  factory WorkoutTotals.of(Workout workout) {
    final sets = [for (final e in workout.exercises) ...e.sets];
    return WorkoutTotals(
      sets: workSetCount(sets),
      volume: volumeOf(sets),
      exercises: workout.exercises.where((e) => e.sets.isNotEmpty).length,
      warmupSets: sets.where(isDoneWarmup).length,
      duration: workoutDuration(workout),
    );
  }

  /// Work sets; warm-ups are not counted.
  final int sets;
  final double volume;
  final int exercises;

  /// Warm-ups with something done in them, apart from [sets].
  final int warmupSets;
  final Duration? duration;

  /// Only warm-ups were done: no work, so no volume to speak of either.
  bool get isWarmupOnly => sets == 0 && warmupSets > 0;
}

/// From the start to the finish, or to the last set of a workout that was
/// never finished, pauses left out. `null` when that says nothing: no sets,
/// or a span longer than [longest] (a set added days later).
Duration? workoutDuration(
  Workout workout, {
  Duration longest = const Duration(hours: 6),
}) {
  DateTime? end = workout.completedAt;
  if (end == null) {
    for (final exercise in workout.exercises) {
      for (final set in exercise.sets) {
        if (end == null || set.loggedAt.isAfter(end)) end = set.loggedAt;
      }
    }
  }
  if (end == null) return null;
  final span = end.difference(workout.startedAt) - pausedBy(workout, end);
  return span <= Duration.zero || span > longest ? null : span;
}
