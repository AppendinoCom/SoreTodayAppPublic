import '../cardio/heart_zones.dart';
import '../cardio/zone_live.dart';
import '../settings/app_prefs.dart';

/// The zones [prefs] give with a [resting] heart rate, in [year]: the
/// lifter's own boundaries, else from the heart-rate reserve with the
/// maximum set or estimated from the year of birth. `null` while nothing
/// is known.
HeartZones? zonesOfPrefs(
  AppPrefs prefs, {
  double? resting,
  required int year,
}) =>
    HeartZones.parse(prefs.heartZones) ??
    _reserveZones(prefs, resting: resting, year: year);

/// The zones worked out for the lifter, whatever they typed themselves:
/// from the heart-rate reserve, else from the maximum heart rate alone,
/// set or estimated from the year of birth. `null` when neither is known,
/// for zones would then only be assumed.
AutomaticZones? automaticZonesOf(
  AppPrefs prefs, {
  double? resting,
  required int year,
}) {
  final reserve = _reserveZones(prefs, resting: resting, year: year);
  if (reserve != null) return (zones: reserve, from: ZonesFrom.reserve);
  final birth = prefs.birthYear;
  if (prefs.maxHeartRate == null && birth == null) return null;
  return (
    zones: zonesOfMaxHeartRate(
      max: prefs.maxHeartRate,
      age: birth == null ? null : year - birth,
    ),
    from: ZonesFrom.maximum,
  );
}

HeartZones? _reserveZones(
  AppPrefs prefs, {
  required double? resting,
  required int year,
}) {
  final max = prefs.maxHeartRate;
  if (resting != null && max != null) {
    return HeartZones.fromReserve(resting: resting.round(), max: max);
  }
  final birth = prefs.birthYear;
  return heartZonesOf(
    resting: resting,
    age: birth == null ? null : year - birth,
  );
}

/// The zones a session is counted in, as a live session shows them and
/// the watch records them: [zonesOfPrefs], else from the maximum heart
/// rate alone (set, estimated from the year of birth, or assumed), so
/// there are always zones.
HeartZones liveZonesOfPrefs(
  AppPrefs prefs, {
  double? resting,
  required int year,
}) {
  final zones = zonesOfPrefs(prefs, resting: resting, year: year);
  if (zones != null) return zones;
  final birth = prefs.birthYear;
  return zonesOfMaxHeartRate(
    max: prefs.maxHeartRate,
    age: birth == null ? null : year - birth,
  );
}

/// The median of the resting heart rates [values]; `null` for none.
double? medianHeartRate(Iterable<double> values) {
  if (values.isEmpty) return null;
  final sorted = values.toList()..sort();
  final middle = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[middle]
      : (sorted[middle - 1] + sorted[middle]) / 2;
}
