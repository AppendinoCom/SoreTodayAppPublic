import '../cardio/heart_zones.dart';

/// One heart-rate reading of the health store.
class HeartRateSample {
  const HeartRateSample(this.at, this.beatsPerMinute);

  final DateTime at;
  final double beatsPerMinute;
}

/// A reading stands for the time until the next one, but never for more
/// than this: a gap (the watch was off) is not time at that rate.
const maxReadingSeconds = 60;

/// The heart rate over one workout: what the load model and the cardio
/// screens read of an imported session.
class WorkoutHeartRate {
  const WorkoutHeartRate({
    required this.average,
    required this.max,
    this.zoneSeconds,
  });

  /// Time-weighted, beats per minute.
  final int average;
  final int max;

  /// Seconds in zones 1 to 5; `null` without the lifter's zones.
  final List<int>? zoneSeconds;
}

/// The heart rate of a workout from [start] to [end] out of the store's
/// [samples]: each reading inside it counts for the time to the next one
/// (at most [maxReadingSeconds]); with [zones], that time goes to the
/// reading's zone. `null` without a reading inside the workout.
WorkoutHeartRate? workoutHeartRateOf(
  Iterable<HeartRateSample> samples, {
  required DateTime start,
  required DateTime end,
  HeartZones? zones,
}) {
  final inside = [
    for (final s in samples)
      if (!s.at.isBefore(start) && !s.at.isAfter(end) && s.beatsPerMinute > 0)
        s,
  ]..sort((a, b) => a.at.compareTo(b.at));
  if (inside.isEmpty) return null;
  final seconds = zones == null ? null : List.filled(5, 0);
  var weighted = 0.0, time = 0, top = 0.0;
  for (final (i, sample) in inside.indexed) {
    final until = i + 1 < inside.length ? inside[i + 1].at : end;
    final span = until
        .difference(sample.at)
        .inSeconds
        .clamp(0, maxReadingSeconds);
    weighted += sample.beatsPerMinute * span;
    time += span;
    if (sample.beatsPerMinute > top) top = sample.beatsPerMinute;
    if (seconds != null) {
      seconds[zones!.zoneOf(sample.beatsPerMinute.round()) - 1] += span;
    }
  }
  final average = time == 0
      ? inside.fold(0.0, (sum, s) => sum + s.beatsPerMinute) / inside.length
      : weighted / time;
  return WorkoutHeartRate(
    average: average.round(),
    max: top.round(),
    zoneSeconds: seconds,
  );
}
