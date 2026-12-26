import 'cardio_segment.dart';
import 'cardio_session.dart';

/// How much a minute in each heart-rate zone (1 to 5) counts against a
/// minute in zone 3: an easy minute a little over half, a minute at the
/// top more than twice. Our own steps, rising faster towards the top
/// because hard minutes cost far more than easy ones.
const zoneWeights = [0.4, 0.6, 1.0, 1.6, 2.2];

/// From this zone on a session is hard.
const hardZone = 4;

/// A session is hard when this share of its recorded time or more was in
/// zones 4 and 5.
const hardZoneShare = 0.4;

/// What told how hard a session was.
enum IntensitySource {
  /// The time in each heart-rate zone a watch or the health store gave.
  heartRate,

  /// How hard it felt, 1 to 10, as the lifter logged it.
  effort,

  /// The plan: its segments' efforts, the kind of session or the effort
  /// of a planned activity.
  plan,

  /// Nothing: a moderate session.
  neutral,
}

/// How hard a cardio session was or is meant to be: the weight of one of
/// its minutes ([zoneWeights]) and whether it counts as hard.
class CardioIntensity {
  const CardioIntensity._(this.weight, this.isHard, this.source);

  /// A session at [zone] all the way.
  factory CardioIntensity.ofZone(
    int zone, {
    IntensitySource source = IntensitySource.plan,
  }) {
    final at = zone.clamp(1, 5);
    return CardioIntensity._(zoneWeights[at - 1], at >= hardZone, source);
  }

  /// As hard as it felt: the zone of [effort] (`zoneOfEffort`).
  factory CardioIntensity.ofEffort(int effort) => CardioIntensity.ofZone(
    zoneOfEffort(effort),
    source: IntensitySource.effort,
  );

  /// A session of [type] as the app plans it: recovery walks in zone 1,
  /// easy and long ones in zone 2, tempo, intervals, hills and HIIT in
  /// zone 4 over the whole session, warm-up and easy parts included.
  factory CardioIntensity.ofType(CardioSessionType type) =>
      CardioIntensity.ofZone(switch (type) {
        CardioSessionType.recoveryWalk => 1,
        CardioSessionType.easy ||
        CardioSessionType.long ||
        CardioSessionType.runWalk => 2,
        CardioSessionType.tempo ||
        CardioSessionType.intervals ||
        CardioSessionType.hills ||
        CardioSessionType.hiit => hardZone,
      });

  /// Nothing known: zone 3, moderate.
  static const neutral = CardioIntensity._(1, false, IntensitySource.neutral);

  /// The first of these that says anything: the time in each zone
  /// ([zoneSeconds]), the [effort] the lifter felt, the planned [parts]
  /// (each a zone and how long it lasts), the [plannedZone] of the whole
  /// session; else [neutral].
  static CardioIntensity resolve({
    List<int>? zoneSeconds,
    int? effort,
    List<({int zone, int seconds})> parts = const [],
    int? plannedZone,
  }) {
    if (zoneSeconds != null) {
      final zones = _ofZoneSeconds(zoneSeconds);
      if (zones != null) return zones;
    }
    if (effort != null) return CardioIntensity.ofEffort(effort);
    if (parts.isNotEmpty) return _ofParts(parts);
    if (plannedZone != null) return CardioIntensity.ofZone(plannedZone);
    return neutral;
  }

  /// The weight of one minute, against a minute in zone 3.
  final double weight;

  /// Mostly in the top zones, felt hard (7 or more of 10) or planned
  /// with hard work in it.
  final bool isHard;
  final IntensitySource source;
}

/// The time-weighted zone weights of [seconds]; hard when
/// [hardZoneShare] of the time or more was in zones 4 and 5. `null`
/// without any time.
CardioIntensity? _ofZoneSeconds(List<int> seconds) {
  var total = 0, weighted = 0.0, top = 0;
  for (var zone = 1; zone <= 5 && zone <= seconds.length; zone++) {
    final s = seconds[zone - 1];
    total += s;
    weighted += s * zoneWeights[zone - 1];
    if (zone >= hardZone) top += s;
  }
  if (total <= 0) return null;
  return CardioIntensity._(
    weighted / total,
    top >= total * hardZoneShare,
    IntensitySource.heartRate,
  );
}

/// The planned parts weighed by their time (all alike when none has a
/// time); hard when any of them is in zone 4 or above.
CardioIntensity _ofParts(List<({int zone, int seconds})> parts) {
  final timed = parts.any((p) => p.seconds > 0);
  var total = 0.0, weighted = 0.0;
  var hard = false;
  for (final part in parts) {
    final zone = part.zone.clamp(1, 5);
    final time = timed ? part.seconds.toDouble() : 1.0;
    total += time;
    weighted += time * zoneWeights[zone - 1];
    if (zone >= hardZone) hard = true;
  }
  return CardioIntensity._(
    total == 0 ? 1 : weighted / total,
    hard,
    IntensitySource.plan,
  );
}
