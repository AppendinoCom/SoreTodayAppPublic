import 'dart:math' as math;

import 'sleep_rules.dart';

const _minutesPerDay = 24 * 60;

/// The usual bedtime, in minutes after midnight, of the [bedtimes] of
/// the last nights (minutes after midnight, nights without one left out):
/// their mean on the clock face, so 23:50 and 00:10 average to midnight
/// (docs/WELLNESS.md §2.1). `null` with fewer than
/// [SleepRules.bedtimeMinimumNights], or when they cancel out (bedtimes
/// spread evenly round the clock have no mean).
int? usualBedtime(Iterable<int> bedtimes) {
  final list = bedtimes.toList();
  if (list.length < SleepRules.bedtimeMinimumNights) return null;
  var x = 0.0;
  var y = 0.0;
  for (final minutes in list) {
    final angle = 2 * math.pi * minutes / _minutesPerDay;
    x += math.cos(angle);
    y += math.sin(angle);
  }
  if (x.abs() < 1e-9 && y.abs() < 1e-9) return null;
  final angle = math.atan2(y, x);
  return (angle / (2 * math.pi) * _minutesPerDay).round() % _minutesPerDay;
}

/// The minutes between two clock times the shortest way round: 23:50 and
/// 00:10 are 20 apart.
int clockDeviation(int a, int b) {
  final d = (a - b).abs() % _minutesPerDay;
  return math.min(d, _minutesPerDay - d);
}

/// The minutes after midnight of [moment] on the wall clock.
int minuteOfDay(DateTime moment) {
  final local = moment.toLocal();
  return local.hour * 60 + local.minute;
}
