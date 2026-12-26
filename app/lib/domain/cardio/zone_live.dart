import 'heart_zones.dart';

/// The maximum heart rate assumed when neither a set maximum nor a year
/// of birth is known (Tanaka's estimate for a 25-year-old).
const assumedMaxHeartRate = 190;

/// Zones when the lifter's own cannot be worked out (no boundaries set,
/// no resting rate): from the maximum heart rate alone, zone 2 from 60 %,
/// 3 from 70 %, 4 from 80 % and 5 from 90 % of it. The maximum is [max]
/// when set, else estimated from [age], else [assumedMaxHeartRate].
HeartZones zonesOfMaxHeartRate({int? max, int? age}) {
  final top = max ?? (age == null ? null : estimatedMaxHeartRate(age));
  final m = top ?? assumedMaxHeartRate;
  int at(double share) => (m * share).round();
  return HeartZones([at(0.6), at(0.7), at(0.8), at(0.9)]);
}

/// Where [bpm] sits in its zone: the zone, 1 to 5, and how far through
/// it, 0 at its low end to 1 at its high end. Zone 1 has no low end and
/// zone 5 no high end, so they are taken as wide as their neighbour
/// (zone 2 and zone 4).
({int zone, double position}) zonePositionOf(HeartZones zones, int bpm) {
  final zone = zones.zoneOf(bpm);
  final l = zones.lowers;
  final (low, high) = switch (zone) {
    1 => (l[0] - (l[1] - l[0]), l[0]),
    5 => (l[3], l[3] + (l[3] - l[2])),
    _ => (l[zone - 2], l[zone - 1]),
  };
  final span = high - low;
  final share = span <= 0 ? 0.0 : (bpm - low) / span;
  return (zone: zone, position: share.clamp(0.0, 1.0));
}

/// Heart rate over a session, as readings come in: the time in each zone
/// and the time-weighted average. The time from one reading to the next
/// counts at the earlier reading; a gap over two minutes (no readings,
/// the app asleep) and time while paused do not count. Immutable: each
/// reading gives a new tracker. Time is passed in.
class ZoneTracker {
  const ZoneTracker({
    this.zoneSeconds = const [0, 0, 0, 0, 0],
    this.heartSum = 0,
    this.heartSeconds = 0,
    this.lastAt,
    this.lastBpm,
  });

  /// Seconds in zones 1 to 5.
  final List<double> zoneSeconds;

  /// Sum of bpm × seconds, and the seconds it covers.
  final double heartSum;
  final double heartSeconds;
  final DateTime? lastAt;
  final int? lastBpm;

  static const maxGap = Duration(minutes: 2);

  /// Time-weighted average heart rate; `null` before any time counted.
  int? get average =>
      heartSeconds > 0 ? (heartSum / heartSeconds).round() : null;

  /// Whole seconds spent in [zone] (1 to 5).
  int secondsIn(int zone) => zoneSeconds[zone - 1].floor();

  /// The tracker after a reading of [bpm] at [at] (`null`: no reading,
  /// only time passing), under [zones]. With [isPaused] the time since
  /// the last reading does not count.
  ZoneTracker add(
    int? bpm,
    DateTime at, {
    required HeartZones zones,
    bool isPaused = false,
  }) {
    final last = lastAt;
    final held = lastBpm;
    var seconds = zoneSeconds;
    var sum = heartSum;
    var covered = heartSeconds;
    if (last != null && held != null && !isPaused) {
      final step = at.difference(last);
      if (step > Duration.zero && step <= maxGap) {
        final s = step.inMilliseconds / 1000;
        seconds = [...seconds];
        seconds[zones.zoneOf(held) - 1] += s;
        sum += held * s;
        covered += s;
      }
    }
    return ZoneTracker(
      zoneSeconds: seconds,
      heartSum: sum,
      heartSeconds: covered,
      lastAt: at,
      lastBpm: bpm ?? held,
    );
  }
}
