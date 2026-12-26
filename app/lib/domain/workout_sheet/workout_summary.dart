import '../cardio/cardio.dart';
import '../cardio/cardio_progress.dart';
import '../cardio/guided_result.dart';
import '../model/planned_set.dart';

export '../cardio/cardio.dart' show CardioTotals;
import '../model/workout.dart';
import '../stats/exercise_sessions.dart';
import '../stats/records.dart';
import '../stats/training_sets.dart';
import '../model/workout_time.dart';

/// A finished workout in a few numbers.
class WorkoutSummary {
  const WorkoutSummary({
    required this.duration,
    required this.exerciseCount,
    required this.setCount,
    required this.volume,
    required this.recordExerciseIds,
    this.warmupSetCount = 0,
    this.cardio = const CardioTotals(),
    this.guided,
    this.isCardioOnly = false,
    this.cardioDone,
  });

  /// What [workout] came to. [bestBefore] holds the heaviest weight of each
  /// exercise before this workout; lifting more than that is a record.
  /// [distanceIds] are the exercises logged by distance, whose time and
  /// distance are added up apart from the volume; going further, longer or
  /// faster than their [cardioBefore] records is a record too. Their sets
  /// are not counted as lifted sets. [cardioDone] is how far the
  /// workout's structured cardio sessions got.
  factory WorkoutSummary.of(
    Workout workout, {
    required DateTime now,
    Map<String, num> bestBefore = const {},
    Set<String> distanceIds = const {},
    Map<String, ExerciseRecords> cardioBefore = const {},
    CardioDone? cardioDone,
  }) {
    var setCount = 0;
    var exerciseCount = 0;
    var warmupSetCount = 0;
    var warmedUpExercises = 0;
    var isCardioOnly = true;
    num volume = 0;
    final records = <String>[];
    for (final exercise in workout.exercises) {
      final sets = [
        for (final set in exercise.sets)
          if (set.type != SetType.warmup) set,
      ];
      final warmups = exercise.sets.where(isDoneWarmup).length;
      warmupSetCount += warmups;
      if (warmups > 0) warmedUpExercises++;
      if (sets.isEmpty) continue;
      exerciseCount++;
      final isCardio = isCardioExercise(exercise, distanceIds);
      if (!isCardio) setCount += sets.length;
      isCardioOnly = isCardioOnly && isCardio;
      num heaviest = 0;
      for (final set in sets) {
        final weight = set.weight ?? 0;
        volume += weight * (set.reps ?? 0);
        if (set.reps != null && weight > heaviest) heaviest = weight;
      }
      final id = exercise.exerciseId;
      final best = bestBefore[id];
      if (best != null && heaviest > best ||
          distanceIds.contains(id) &&
              _isCardioRecord(workout, id, cardioBefore[id])) {
        records.add(id);
      }
    }
    return WorkoutSummary(
      duration: activeTime(workout, workout.completedAt ?? now),
      exerciseCount: exerciseCount == 0 ? warmedUpExercises : exerciseCount,
      setCount: setCount,
      warmupSetCount: warmupSetCount,
      volume: volume,
      recordExerciseIds: records,
      cardio: CardioTotals.ofWorkout(workout, distanceIds: distanceIds),
      guided: guidedResultOf(workout),
      isCardioOnly: exerciseCount > 0 && isCardioOnly,
      cardioDone: cardioDone,
    );
  }

  static bool _isCardioRecord(
    Workout workout,
    String exerciseId,
    ExerciseRecords? before,
  ) {
    final session = sessionsOf(exerciseId, [workout]).firstOrNull;
    if (session == null || before == null) return false;
    return recordsBrokenBy(session, before, byDistance: true).isNotEmpty;
  }

  final Duration duration;

  /// Exercises with at least one counted set; for a workout of warm-ups
  /// alone, the exercises warmed up, so it does not read as nothing done.
  final int exerciseCount;

  /// Logged lifting sets, warm-ups and cardio aside.
  final int setCount;

  /// Warm-ups something was done in. Never part of [setCount], [volume] or
  /// the records.
  final int warmupSetCount;

  /// Only warm-ups were done: the sets line names them instead of `0`.
  bool get isWarmupOnly => setCount == 0 && warmupSetCount > 0 && !isCardioOnly;

  /// Weight times reps over those sets, in kilograms.
  final num volume;

  /// Exercises lifted heavier than ever before.
  final List<String> recordExerciseIds;

  /// Time and distance of the exercises done as cardio.
  final CardioTotals cardio;

  /// A guided session's intent and its time in range, when it had a
  /// measured heart rate.
  final GuidedResult? guided;

  /// Every exercise done was cardio: the summary reads as a session, with
  /// no volume or sets.
  final bool isCardioOnly;

  /// How far the structured cardio sessions got: blocks and rounds.
  final CardioDone? cardioDone;
}
