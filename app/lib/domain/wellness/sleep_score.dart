import 'dart:math' as math;

import 'night_sleep.dart';
import 'sleep_rules.dart';

/// The seven contributors of a measured night's Sleep score
/// (docs/WELLNESS.md §2.1), in the order the Sleep page lists them.
enum SleepPart {
  timeAsleep(SleepRules.timeAsleepWeight),
  efficiency(SleepRules.efficiencyWeight),
  continuity(SleepRules.continuityWeight),
  deep(SleepRules.deepWeight),
  rem(SleepRules.remWeight),
  heartRateDip(SleepRules.heartRateDipWeight),
  bedtime(SleepRules.bedtimeWeight);

  const SleepPart(this.weight);

  /// The weight in percent before missing parts drop out.
  final double weight;
}

/// Why a contributor was left out of a night's score.
enum SleepPartMissing {
  /// The source wrote only "asleep": deep and REM are not known.
  noStages,

  /// No heart rate for the waking day before, or none for the night.
  noDayHeartRate,

  /// Fewer than three of the last seven nights have a bedtime.
  fewNights,
}

/// One contributor's points (0–100) and its weight after the missing
/// parts dropped out.
class SleepPartScore {
  const SleepPartScore({
    required this.part,
    required this.points,
    required this.weight,
  });

  final SleepPart part;
  final double points;

  /// Percent, the weights of the present parts summing to 100.
  final double weight;

  /// What the part adds to the score.
  double get share => points * weight / 100;
}

/// The bands of a Sleep score.
enum SleepBand { great, good, fair, poor }

SleepBand sleepBandOf(int score) => score >= SleepRules.greatFrom
    ? SleepBand.great
    : score >= SleepRules.goodFrom
    ? SleepBand.good
    : score >= SleepRules.fairFrom
    ? SleepBand.fair
    : SleepBand.poor;

/// The Sleep score of a measured night and how it was made.
class SleepScore {
  const SleepScore({required this.parts, required this.missing});

  /// The parts that were scored, in [SleepPart] order.
  final List<SleepPartScore> parts;

  /// The parts left out and why.
  final Map<SleepPart, SleepPartMissing> missing;

  /// The weighted sum before rounding.
  double get exact => parts.fold(0.0, (sum, part) => sum + part.share);

  int get score => exact.round().clamp(0, 100);

  SleepBand get band => sleepBandOf(score);

  SleepPartScore? partOf(SleepPart part) =>
      parts.where((p) => p.part == part).firstOrNull;
}

/// Points between [zero] and [full], linear, held within 0 … 100.
double linearPoints(double value, double zero, double full) =>
    (100 * (value - zero) / (full - zero)).clamp(0, 100).toDouble();

/// The deep target as a share of sleep needed for a lifter of [age].
double deepTargetShare(int? age) {
  if (age == null) return SleepRules.deepShareUnknownAge;
  const young = SleepRules.deepYoungAge;
  const old = SleepRules.deepOldAge;
  final t = ((age - young) / (old - young)).clamp(0.0, 1.0);
  return SleepRules.deepShareYoung +
      (SleepRules.deepShareOld - SleepRules.deepShareYoung) * t;
}

/// Continuity points for [awakenings].
double continuityPoints(int awakenings) {
  final extra = math.max(0, awakenings - SleepRules.freeAwakenings);
  return math.max(
    SleepRules.continuityFloor,
    100 - SleepRules.pointsPerAwakening * extra,
  );
}

/// Bedtime points for a bedtime [deviation] minutes from the usual one.
double bedtimePoints(int deviation) =>
    math.max(0, 100 * (1 - deviation / SleepRules.bedtimeZeroMinutes));

/// The heart rate dip, `(day − night) / day`; `null` without both.
double? heartRateDip(double? dayHr, double? nightHr) {
  if (dayHr == null || nightHr == null || dayHr <= 0) return null;
  return (dayHr - nightHr) / dayHr;
}

/// The Sleep score of a measured [night] against [needed] minutes of sleep
/// needed (§2.1). [bedtimeDeviation] is the minutes between the night's
/// first asleep moment and the usual bedtime; `null` while there is no
/// usual bedtime. Missing parts drop out and the rest scale up to 100 %.
SleepScore measuredSleepScore({
  required NightSleep night,
  required int needed,
  required int? age,
  required double? dayHr,
  required double? nightHr,
  required int? bedtimeDeviation,
}) {
  final raw = <SleepPart, double>{};
  final missing = <SleepPart, SleepPartMissing>{};
  final asleep = night.asleepMinutes.toDouble();
  raw[SleepPart.timeAsleep] = linearPoints(
    asleep / needed,
    SleepRules.timeAsleepZero,
    SleepRules.timeAsleepFull,
  );
  if (night.inBedMinutes > 0) {
    raw[SleepPart.efficiency] = linearPoints(
      asleep / night.inBedMinutes,
      SleepRules.efficiencyZero,
      SleepRules.efficiencyFull,
    );
  }
  raw[SleepPart.continuity] = continuityPoints(night.awakenings);
  final deep = night.deepMinutes;
  final rem = night.remMinutes;
  if (night.hasStages && deep != null && rem != null) {
    raw[SleepPart.deep] = linearPoints(deep / needed, 0, deepTargetShare(age));
    raw[SleepPart.rem] = linearPoints(rem / needed, 0, SleepRules.remShare);
  } else {
    missing[SleepPart.deep] = SleepPartMissing.noStages;
    missing[SleepPart.rem] = SleepPartMissing.noStages;
  }
  final dip = heartRateDip(dayHr, nightHr);
  if (dip != null) {
    raw[SleepPart.heartRateDip] = linearPoints(
      dip,
      SleepRules.dipZero,
      SleepRules.dipFull,
    );
  } else {
    missing[SleepPart.heartRateDip] = SleepPartMissing.noDayHeartRate;
  }
  if (bedtimeDeviation != null) {
    raw[SleepPart.bedtime] = bedtimePoints(bedtimeDeviation);
  } else {
    missing[SleepPart.bedtime] = SleepPartMissing.fewNights;
  }
  final total = raw.keys.fold(0.0, (sum, part) => sum + part.weight);
  return SleepScore(
    parts: [
      for (final part in SleepPart.values)
        if (raw[part] case final points?)
          SleepPartScore(
            part: part,
            points: points,
            weight: part.weight * 100 / total,
          ),
    ],
    missing: missing,
  );
}
