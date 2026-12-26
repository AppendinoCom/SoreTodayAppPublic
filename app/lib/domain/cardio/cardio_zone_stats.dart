import '../stats/periods.dart';
import 'cardio_log.dart';
import 'heart_zones.dart';

/// Time in each heart-rate zone in one week.
typedef ZoneWeek = ({DateTime weekStart, ZoneSeconds seconds});

/// The last [weeks] weeks up to the week of [now], oldest first: seconds
/// in zones 1–5 from the cardio the watch recorded.
List<ZoneWeek> zoneWeeks(
  Iterable<CardioActivity> activities, {
  required DateTime now,
  int weeks = 8,
}) {
  final last = weekStartOf(now);
  final starts = [for (var i = weeks - 1; i >= 0; i--) addWeeks(last, -i)];
  final totals = {
    for (final start in starts) start: const <int>[0, 0, 0, 0, 0],
  };
  for (final a in activities) {
    final zones = a.zoneSeconds;
    final start = weekStartOf(a.at);
    final week = totals[start];
    if (zones == null || week == null) continue;
    totals[start] = addZoneSeconds(week, zones);
  }
  return [
    for (final start in starts) (weekStart: start, seconds: totals[start]!),
  ];
}

/// How well sessions with a planned zone kept to it, 0–1: their seconds
/// in the planned zone over all their seconds; `null` with none.
double? onTarget(Iterable<CardioActivity> activities) {
  var inZone = 0;
  var total = 0;
  for (final a in activities) {
    final zones = a.zoneSeconds;
    final target = a.targetZone;
    if (zones == null || target == null) continue;
    inZone += zones[target - 1];
    total += zones.fold<int>(0, (sum, s) => sum + s);
  }
  return total == 0 ? null : inZone / total;
}
