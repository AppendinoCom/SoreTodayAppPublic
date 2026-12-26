import 'dart:math' as math;

import 'sleep_rules.dart';
import 'sleep_score.dart';

/// The Sleep score of a night logged in the check-in (docs/WELLNESS.md
/// §2.5): time asleep against sleep needed, the quality answer and the
/// bedtime, each 0 … 1.
class LoggedSleepScore {
  const LoggedSleepScore({
    required this.time,
    required this.quality,
    required this.bedtime,
    required this.bedtimeKnown,
  });

  /// `D`, `Q` and `C` of §2.5.
  final double time;
  final double quality;
  final double bedtime;

  /// Whether [bedtime] came from a usual bedtime or stands in for one.
  final bool bedtimeKnown;

  double get timeShare => 100 * SleepRules.loggedTimeWeight * time;
  double get qualityShare => 100 * SleepRules.loggedQualityWeight * quality;
  double get bedtimeShare => 100 * SleepRules.loggedBedtimeWeight * bedtime;

  /// The sum before rounding.
  double get exact => timeShare + qualityShare + bedtimeShare;

  int get score =>
      exact.round().clamp(SleepRules.loggedLowest, SleepRules.loggedHighest);

  SleepBand get band => sleepBandOf(score);
}

/// A logged night's minutes asleep: bedtime to wake time, held within
/// 0 … 16 hours.
int loggedAsleep(int minutes) =>
    minutes.clamp(0, SleepRules.loggedLongestMinutes);

/// The score of a logged night of [asleep] minutes against [needed], with
/// the 1–5 [quality] answer, the bedtime [deviation] minutes from the
/// usual one (`null` without a usual bedtime).
LoggedSleepScore loggedSleepScore({
  required int asleep,
  required int needed,
  required int quality,
  required int? deviation,
}) {
  final share = needed <= 0 ? 1.0 : math.min(1.0, asleep / needed);
  return LoggedSleepScore(
    time: math.pow(share, SleepRules.loggedTimeExponent).toDouble(),
    quality: ((quality - 1) / 4).clamp(0.0, 1.0),
    bedtime: deviation == null
        ? SleepRules.loggedBedtimeUnknown
        : bedtimePoints(deviation) / 100,
    bedtimeKnown: deviation != null,
  );
}
