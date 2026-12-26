/// Five heart-rate zones like Apple's Workout app (docs/WATCH_APP.md, §4).
///
/// Automatic zones come from the heart-rate reserve, the gap between the
/// maximum and the resting heart rate; manual ones from the lifter's own
/// four boundaries.
class HeartZones {
  /// [lowers] are the lowest bpm of zones 2 to 5, rising.
  const HeartZones(this.lowers) : assert(lowers.length == 4);

  /// From the reserve: zone 1 from 50 %, 2 from 60 %, 3 from 70 %, 4 from
  /// 80 %, 5 from 90 % of it above the resting rate.
  factory HeartZones.fromReserve({required int resting, required int max}) {
    final reserve = max - resting;
    int at(double share) => (resting + reserve * share).round();
    return HeartZones([at(0.6), at(0.7), at(0.8), at(0.9)]);
  }

  /// Saved as `"133,146,159,172"`; `null` when unreadable.
  static HeartZones? parse(String? text) {
    final parts = text?.split(',').map((p) => int.tryParse(p.trim())).toList();
    if (parts == null || parts.length != 4 || parts.contains(null)) return null;
    final values = parts.cast<int>();
    for (var i = 1; i < values.length; i++) {
      if (values[i] <= values[i - 1]) return null;
    }
    return HeartZones(values);
  }

  final List<int> lowers;

  /// Zone 1 to 5 of [bpm]; below zone 1 counts as zone 1.
  int zoneOf(int bpm) {
    var zone = 1;
    for (final lower in lowers) {
      if (bpm >= lower) zone++;
    }
    return zone;
  }

  /// The bpm range of [zone]: `(low, high)`, `high` exclusive; zone 1 has
  /// no low and zone 5 no high.
  (int?, int?) rangeOf(int zone) => (
    zone <= 1 ? null : lowers[zone - 2],
    zone >= 5 ? null : lowers[zone - 1],
  );

  String format() => lowers.join(',');

  @override
  bool operator ==(Object other) =>
      other is HeartZones && other.format() == format();

  @override
  int get hashCode => format().hashCode;
}

/// The maximum heart rate for [age] until a measured one is known
/// (Tanaka: 208 − 0.7 × age).
int estimatedMaxHeartRate(int age) => (208 - 0.7 * age).round();

/// The zones in use: the lifter's own when set, else from the reserve
/// with the measured [maxSeen] when higher than the estimate. `null`
/// without a resting rate or an age.
HeartZones? heartZonesOf({
  HeartZones? manual,
  double? resting,
  int? age,
  int? maxSeen,
}) {
  if (manual != null) return manual;
  if (resting == null || age == null) return null;
  final estimate = estimatedMaxHeartRate(age);
  final max = maxSeen != null && maxSeen > estimate ? maxSeen : estimate;
  return HeartZones.fromReserve(resting: resting.round(), max: max);
}

/// What automatic zones were worked out from: the heart-rate reserve, or
/// the maximum heart rate alone while no resting rate is known.
enum ZonesFrom { reserve, maximum }

/// Zones worked out for the lifter, not typed by them.
typedef AutomaticZones = ({HeartZones zones, ZonesFrom from});

/// The zone colours, the same on the watch and the phone (`#RRGGBB`).
const heartZoneColors = ['#5B8DB8', '#3CC57E', '#E8B429', '#F07C2E', '#FF4F8B'];

/// Seconds in each zone: five numbers, zone 1 first.
typedef ZoneSeconds = List<int>;

/// Adds [b] to [a], zone by zone.
ZoneSeconds addZoneSeconds(ZoneSeconds a, ZoneSeconds b) => [
  for (var i = 0; i < 5; i++)
    (i < a.length ? a[i] : 0) + (i < b.length ? b[i] : 0),
];

/// The share of [seconds] spent in [zone], 0–1:
/// how well a session kept to its planned zone ("on target").
double onTargetShare(ZoneSeconds seconds, int zone) {
  final total = seconds.fold<int>(0, (a, b) => a + b);
  if (total == 0) return 0;
  return seconds[zone - 1] / total;
}
