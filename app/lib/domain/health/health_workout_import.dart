import '../cardio/cardio_entry.dart';
import '../cardio/cardio_metrics.dart';
import '../cardio/cardio_modality.dart';
import '../heart_rate/workout_heart_rate.dart';
import '../model/workout.dart';
import 'health_store.dart';

/// Workouts shorter than this are not imported: a mis-tap, a stray
/// auto-detected walk to the car.
const minImportSeconds = 5 * 60;

/// How a workout the store files as [type] is logged here; `null` for
/// lifting, which comes without sets and is left out. A run or a ride the
/// store marks [indoor] is a treadmill run or a stationary bike.
CardioModality? modalityOfHealthType(
  HealthWorkoutType type, {
  bool indoor = false,
}) => switch (type) {
  HealthWorkoutType.strength => null,
  HealthWorkoutType.running when indoor => CardioModality.treadmill,
  HealthWorkoutType.running => CardioModality.outdoorRun,
  HealthWorkoutType.walking => CardioModality.walk,
  HealthWorkoutType.cycling when indoor => CardioModality.bike,
  HealthWorkoutType.cycling => CardioModality.outdoorCycle,
  HealthWorkoutType.rowing => CardioModality.rowing,
  HealthWorkoutType.swimming => CardioModality.swim,
  HealthWorkoutType.elliptical => CardioModality.elliptical,
  HealthWorkoutType.stairs => CardioModality.stairClimber,
  HealthWorkoutType.hiking => CardioModality.hike,
  HealthWorkoutType.hiit ||
  HealthWorkoutType.soccer ||
  HealthWorkoutType.tennis ||
  HealthWorkoutType.yoga ||
  HealthWorkoutType.skiing ||
  HealthWorkoutType.other ||
  HealthWorkoutType.mixedCardio => CardioModality.other,
};

/// The store's workouts to log here as cardio, oldest first.
///
/// Left out: what this app or its watch wrote ([HealthWorkoutSample.fromThisApp]),
/// what was handled before ([seen] holds sample ids), lifting, anything
/// under [minImportSeconds], and the same session twice: a sample that
/// overlaps a workout of this app ([existing], recorded on the phone or
/// the watch) or another sample by half of the shorter one or more.
List<({String sampleId, HealthWorkoutSample sample, CardioEntry entry})>
healthWorkoutsToImport(
  Iterable<HealthWorkoutSample> samples, {
  required Iterable<Workout> existing,
  required Set<String> seen,
  required DateTime now,
}) {
  final taken = [
    for (final workout in existing)
      (workout.startedAt, workout.completedAt ?? now),
  ];
  final ordered = [...samples]
    ..sort((a, b) {
      final byLength = b.seconds.compareTo(a.seconds);
      return byLength != 0 ? byLength : a.start.compareTo(b.start);
    });
  final chosen = <HealthWorkoutSample>[];
  for (final sample in ordered) {
    if (sample.fromThisApp || seen.contains(sample.sampleId)) continue;
    if (modalityOfHealthType(sample.type) == null) continue;
    if (sample.seconds < minImportSeconds) continue;
    final span = (sample.start, sample.end);
    if (taken.any((other) => _sameSession(span, other))) continue;
    chosen.add(sample);
    taken.add(span);
  }
  chosen.sort((a, b) => a.start.compareTo(b.start));
  return [
    for (final sample in chosen)
      (
        sampleId: sample.sampleId,
        sample: sample,
        entry: importedEntry(sample)!,
      ),
  ];
}

/// [sample] as a session to log: its modality, time and distance, its
/// climb, and its [heartRate] (average, maximum and the time in each
/// zone) when the store has readings for it. `null` for lifting.
CardioEntry? importedEntry(
  HealthWorkoutSample sample, {
  WorkoutHeartRate? heartRate,
}) {
  final modality = modalityOfHealthType(sample.type, indoor: sample.indoor);
  if (modality == null) return null;
  final metrics = CardioMetrics(
    heartRate: heartRate?.average,
    maxHeartRate: heartRate?.max,
    zoneSeconds: heartRate?.zoneSeconds,
    elevation: sample.climbMeters,
  );
  return CardioEntry(
    modality: modality,
    start: sample.start,
    seconds: sample.seconds,
    meters: sample.meters,
    metrics: metrics.isEmpty ? null : metrics,
  );
}

/// Two spans overlap by half of the shorter one or more.
bool _sameSession((DateTime, DateTime) a, (DateTime, DateTime) b) {
  final start = a.$1.isAfter(b.$1) ? a.$1 : b.$1;
  final end = a.$2.isBefore(b.$2) ? a.$2 : b.$2;
  final overlap = end.difference(start).inSeconds;
  if (overlap <= 0) return false;
  final lengthA = a.$2.difference(a.$1).inSeconds;
  final lengthB = b.$2.difference(b.$1).inSeconds;
  final shorter = lengthA < lengthB ? lengthA : lengthB;
  return shorter <= 0 || overlap * 2 >= shorter;
}

/// [metrics] with the heart rate of [rate] (average, maximum and, with
/// zones, the time in each); the rest of it kept.
CardioMetrics withHeartRate(CardioMetrics? metrics, WorkoutHeartRate rate) =>
    CardioMetrics.fromJson({
      ...?metrics?.toJson(),
      'hr': rate.average,
      'hrMax': rate.max,
      'zones': ?rate.zoneSeconds,
    })!;

/// Workouts imported before heart rate was read (marked
/// `Workout.importedFrom`, or with their ids in [imported] from before the
/// mark) that still have no time in zones, each with the store's sample it
/// came from: one of another app that started within a second of it.
List<({HealthWorkoutSample sample, Workout workout})> heartRateBackfill(
  Iterable<HealthWorkoutSample> samples, {
  required Iterable<Workout> workouts,
  required Set<String> imported,
}) {
  final waiting = [
    for (final workout in workouts)
      if ((workout.isImported || imported.contains(workout.id)) &&
          !_hasZones(workout))
        workout,
  ];
  return [
    for (final workout in waiting)
      for (final sample in samples)
        if (!sample.fromThisApp &&
            sample.start.difference(workout.startedAt).inSeconds.abs() <= 1)
          (sample: sample, workout: workout),
  ];
}

bool _hasZones(Workout workout) => workout.exercises.any(
  (e) => e.sets.any((s) => s.cardio?.zoneSeconds != null),
);
