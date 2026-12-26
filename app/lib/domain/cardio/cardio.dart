import '../model/exercise.dart';
import '../model/slot.dart';
import '../model/workout.dart';
import '../settings/distance_unit.dart';

/// The ids of [exercises] logged by time and distance.
Set<String> distanceExerciseIds(Iterable<Exercise> exercises) => {
  for (final exercise in exercises)
    if (exercise.inputMode == SetInputMode.distance) exercise.id,
};

/// Whether [exercise] was done as cardio: logged by distance (its id is
/// among [distanceIds], the exercises logged by distance) or with a
/// distance on any of its sets.
bool isCardioExercise(WorkoutExercise exercise, Set<String> distanceIds) =>
    distanceIds.contains(exercise.exerciseId) ||
    exercise.sets.any((set) => set.meters != null);

/// Seconds per one [unit] (per kilometre, per mile); `null` without both a
/// time and a distance.
double? paceOf(num? seconds, num? meters, DistanceUnit unit) {
  if (seconds == null || meters == null || seconds <= 0 || meters <= 0) {
    return null;
  }
  return seconds / unit.fromMeters(meters);
}

/// [unit]s per hour; `null` without both a time and a distance.
double? speedOf(num? seconds, num? meters, DistanceUnit unit) {
  if (seconds == null || meters == null || seconds <= 0 || meters <= 0) {
    return null;
  }
  return unit.fromMeters(meters) / (seconds / 3600);
}

/// Time and distance added up over sets logged by distance. Kept apart
/// from lifted volume: a kilometre is not a kilogram.
class CardioTotals {
  const CardioTotals({this.seconds = 0, this.meters = 0, this.heartRate});

  /// The totals of [sets] of one exercise done as cardio, warm-ups
  /// included: a warm-up jog was still run.
  factory CardioTotals.of(Iterable<LoggedSet> sets) {
    var seconds = 0, beats = 0, timed = 0;
    num meters = 0;
    for (final set in sets) {
      seconds += set.seconds ?? 0;
      meters += set.meters ?? 0;
      final heart = set.cardio?.heartRate, time = set.seconds ?? 0;
      if (heart != null && time > 0) {
        beats += heart * time;
        timed += time;
      }
    }
    return CardioTotals(
      seconds: seconds,
      meters: meters,
      heartRate: timed == 0 ? null : (beats / timed).round(),
    );
  }

  /// The totals of the exercises of [workout] done as cardio (see
  /// [isCardioExercise]); a workout without any comes to [isEmpty].
  factory CardioTotals.ofWorkout(
    Workout workout, {
    Set<String> distanceIds = const {},
  }) => CardioTotals.of([
    for (final exercise in workout.exercises)
      if (isCardioExercise(exercise, distanceIds)) ...exercise.sets,
  ]);

  final int seconds;
  final num meters;

  /// The average heart rate over the sets that have one, by their time;
  /// `null` when none was measured.
  final int? heartRate;

  bool get isEmpty => seconds == 0 && meters == 0;
}
