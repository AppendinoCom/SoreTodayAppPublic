import 'dart:math' as math;

import '../week_plan/calendar_day.dart';
import 'baseline.dart';
import 'check_in.dart';
import 'readiness_rules.dart';
import 'readiness_warnings.dart';
import 'wellness_day.dart';

export 'readiness_warnings.dart';

/// The bands of Readiness: 67+ High, 34–66 Moderate, under 34 Low.
enum ReadinessBand { low, moderate, high }

ReadinessBand readinessBandOf(int score) => score >= ReadinessRules.highFrom
    ? ReadinessBand.high
    : score >= ReadinessRules.moderateFrom
    ? ReadinessBand.moderate
    : ReadinessBand.low;

/// The four parts of Readiness (docs/WELLNESS.md §3.1).
enum ReadinessPartKind {
  hrv(ReadinessRules.hrvWeight),
  nightHr(ReadinessRules.nightHrWeight),
  sleep(ReadinessRules.sleepWeight),
  body(ReadinessRules.bodyWeight);

  const ReadinessPartKind(this.weight);

  /// The weight with all four parts there.
  final double weight;
}

/// Where a heart part's value came from: the health store, or typed into
/// the check-in (a signal of its own kind with its own baseline).
enum SignalSource { measured, typed }

/// `points(z) = 100 / (1 + e^(−1.25 × (z + 0.5)))`, `z` held within ±3: a
/// night at the lifter's normal gives 65, one sd better 87, one worse 35.
double readinessPoints(double z) {
  final held = z.clamp(-ReadinessRules.zLimit, ReadinessRules.zLimit);
  return 100 /
      (1 +
          math.exp(
            -ReadinessRules.curveSlope * (held + ReadinessRules.curveShift),
          ));
}

/// One part of the score.
class ReadinessPart {
  const ReadinessPart({
    required this.kind,
    required this.points,
    this.value,
    this.z,
    this.baseline,
    this.source,
  });

  final ReadinessPartKind kind;

  /// 0 … 100.
  final double points;

  /// HRV in ms, night heart rate in bpm, the Sleep score; `null` for Body.
  final double? value;

  /// How far from the normal, signed so that positive is better (heart
  /// parts only), not held.
  final double? z;

  /// The normal the heart parts were measured against.
  final Baseline? baseline;
  final SignalSource? source;
}

/// Where the number comes from, as the page says it.
enum ReadinessSource { watch, checkIn, both }

/// Readiness of one morning and what it is made of.
class Readiness {
  const Readiness({
    required this.parts,
    required this.warnings,
    required this.loadPenalty,
    required this.source,
    this.yesterdayStrain,
    this.soreness,
  });

  /// The parts that are there, in the order of [ReadinessPartKind].
  final List<ReadinessPart> parts;
  final Warnings warnings;

  /// Points off for yesterday's Strain, only without either heart part.
  final double loadPenalty;
  final ReadinessSource source;

  /// The Strain of the day before, the load penalty's input.
  final double? yesterdayStrain;

  /// The check-in's soreness answer (1–5) behind the Body part; `null`
  /// without a check-in.
  final int? soreness;

  ReadinessPart? part(ReadinessPartKind kind) {
    for (final part in parts) {
      if (part.kind == kind) return part;
    }
    return null;
  }

  /// The weights of the parts that are there; each part's share is its
  /// weight ÷ this.
  double get totalWeight =>
      parts.fold(0, (sum, part) => sum + part.kind.weight);

  /// The share of [part] after the missing parts dropped out.
  double shareOf(ReadinessPart part) => part.kind.weight / totalWeight;

  /// The weighted mean of the parts that are there.
  double get weighted =>
      parts.fold(0.0, (sum, p) => sum + p.points * p.kind.weight) / totalWeight;

  /// The number before rounding.
  double get exact => weighted - warnings.total - loadPenalty;

  int get score =>
      exact.round().clamp(ReadinessRules.lowest, ReadinessRules.highest);

  ReadinessBand get band => readinessBandOf(score);

  /// Whether a heart part's normal is still being learned: the score is
  /// shown with "Learning your normal".
  bool get learning =>
      parts.any((p) => p.baseline?.state == BaselineState.learning);

  /// Whether HRV is one of the parts.
  bool get hasHrv => part(ReadinessPartKind.hrv) != null;

  bool get hasHeart => hasHrv || part(ReadinessPartKind.nightHr) != null;

  /// *Several signals are outside your normal range.*
  bool get bodySignalsOff {
    final zHr = part(ReadinessPartKind.nightHr)?.z;
    return warnings.total >= ReadinessRules.signalsOffPoints ||
        (warnings.fired >= 2 &&
            zHr != null &&
            zHr <= ReadinessRules.signalsOffHeartZ);
  }
}

/// [readiness] worked out again with the soreness answer at [soreness]
/// (docs/wellness/READINESS_PLAN.md §11.6 rule 4); [readiness] itself
/// without a Body part or a soreness answer.
Readiness withSoreness(Readiness readiness, int soreness) {
  final was = readiness.soreness;
  final body = readiness.part(ReadinessPartKind.body);
  if (was == null || body == null) return readiness;
  // Soreness is one of the Body part's three answers, each 0 … 1 over 4.
  final points = body.points + 100 * (was - soreness) / 4 / 3;
  return Readiness(
    parts: [
      for (final p in readiness.parts)
        p.kind == ReadinessPartKind.body
            ? ReadinessPart(kind: ReadinessPartKind.body, points: points)
            : p,
    ],
    warnings: readiness.warnings,
    loadPenalty: readiness.loadPenalty,
    source: readiness.source,
    yesterdayStrain: readiness.yesterdayStrain,
    soreness: soreness,
  );
}

/// The Body part from the check-in: the mean of rested, soreness and
/// stress, each turned to 0 … 1 with 1 the best, times 100.
double bodyPoints(CheckIn checkIn) =>
    100 *
    ((checkIn.rested - 1) / 4 +
        (5 - checkIn.soreness) / 4 +
        (5 - checkIn.stress) / 4) /
    3;

/// Readiness of the morning of [day] (the stored day; `null` without one)
/// against the measured [baselines] of that day and the [typed] baselines
/// of the check-in's heart values, with the [checkIn], the night's
/// [sleepScore] ([sleepMeasured] when the watch measured it) and
/// [yesterdayStrain]. `null` when neither HRV nor the Body part is there
/// and the night heart rate does not come with Sleep: Sleep alone gives
/// no Readiness, and neither does the night heart rate alone (often the
/// store's resting rate of the day, a sixth of the score at most).
Readiness? readinessOf({
  required WellnessDay? day,
  required Map<BaselineSignal, Baseline> baselines,
  Map<BaselineSignal, Baseline> typed = const {},
  CheckIn? checkIn,
  int? sleepScore,
  bool sleepMeasured = false,
  double? yesterdayStrain,
}) {
  final hrv =
      _measuredHrv(day, baselines[BaselineSignal.hrv]) ??
      _typedHrv(checkIn, typed[BaselineSignal.hrv]);
  final nightHr =
      _measuredHr(day, baselines[BaselineSignal.nightHr]) ??
      _typedHr(checkIn, typed[BaselineSignal.nightHr]);
  final body = checkIn == null
      ? null
      : ReadinessPart(
          kind: ReadinessPartKind.body,
          points: bodyPoints(checkIn),
        );
  final sleep = sleepScore == null
      ? null
      : ReadinessPart(
          kind: ReadinessPartKind.sleep,
          points: sleepScore.toDouble(),
          value: sleepScore.toDouble(),
        );
  if (hrv == null && body == null && (nightHr == null || sleep == null)) {
    return null;
  }
  final parts = [?hrv, ?nightHr, ?sleep, ?body];
  final heart = hrv != null || nightHr != null;
  final watch =
      [hrv, nightHr].any((p) => p?.source == SignalSource.measured) ||
      (sleep != null && sleepMeasured);
  final fromCheckIn =
      body != null ||
      [hrv, nightHr].any((p) => p?.source == SignalSource.typed) ||
      (sleep != null && !sleepMeasured);
  return Readiness(
    parts: parts,
    warnings: warningsOf(day, baselines),
    loadPenalty: heart ? 0 : loadPenaltyOf(yesterdayStrain),
    yesterdayStrain: yesterdayStrain,
    soreness: checkIn?.soreness,
    source: watch && fromCheckIn
        ? ReadinessSource.both
        : watch
        ? ReadinessSource.watch
        : ReadinessSource.checkIn,
  );
}

/// 0.5 for each point of yesterday's Strain above 70, at most 15.
double loadPenaltyOf(double? yesterdayStrain) {
  if (yesterdayStrain == null) return 0;
  return (ReadinessRules.loadPenaltyPerPoint *
          (yesterdayStrain - ReadinessRules.loadPenaltyFrom))
      .clamp(0.0, ReadinessRules.loadPenaltyMost);
}

/// A baseline the score can use: one with a mean, of [kind].
({double mean, double sd})? _usable(Baseline? baseline, String? kind) {
  if (baseline == null || !baseline.exists || baseline.kind != kind) {
    return null;
  }
  final mean = baseline.mean;
  final sd = baseline.sd;
  return mean == null || sd == null ? null : (mean: mean, sd: sd);
}

ReadinessPart? _hrvPart(
  double? ms,
  Baseline? baseline,
  String? kind,
  SignalSource source,
) {
  final normal = _usable(baseline, kind);
  if (ms == null || ms <= 0 || normal == null) return null;
  final z = (math.log(ms) - normal.mean) / normal.sd;
  return ReadinessPart(
    kind: ReadinessPartKind.hrv,
    points: readinessPoints(z),
    value: ms,
    z: z,
    baseline: baseline,
    source: source,
  );
}

ReadinessPart? _hrPart(
  double? bpm,
  Baseline? baseline,
  String? kind,
  SignalSource source,
) {
  final normal = _usable(baseline, kind);
  if (bpm == null || normal == null) return null;
  final z = (normal.mean - bpm) / normal.sd;
  return ReadinessPart(
    kind: ReadinessPartKind.nightHr,
    points: readinessPoints(z),
    value: bpm,
    z: z,
    baseline: baseline,
    source: source,
  );
}

ReadinessPart? _measuredHrv(WellnessDay? day, Baseline? baseline) =>
    _hrvPart(day?.hrv, baseline, day?.hrvKind?.name, SignalSource.measured);

ReadinessPart? _measuredHr(WellnessDay? day, Baseline? baseline) => _hrPart(
  day?.nightHr,
  baseline,
  day?.restingKind?.name,
  SignalSource.measured,
);

ReadinessPart? _typedHrv(CheckIn? checkIn, Baseline? baseline) =>
    _hrvPart(checkIn?.hrv, baseline, typedKind, SignalSource.typed);

ReadinessPart? _typedHr(CheckIn? checkIn, Baseline? baseline) => _hrPart(
  checkIn?.restingHr?.toDouble(),
  baseline,
  typedKind,
  SignalSource.typed,
);

/// The kind of a heart value typed into the check-in: never mixed with
/// a measured one.
const typedKind = 'typed';

/// The baselines of the heart values typed into the [checkIns] for
/// [today], each its own kind (§3.1).
Map<BaselineSignal, Baseline> typedBaselinesOf(
  Iterable<CheckIn> checkIns,
  CalendarDay today,
) => {
  BaselineSignal.hrv: baselineOfValues(BaselineSignal.hrv, {
    for (final c in checkIns)
      if (c.hrv case final hrv? when hrv > 0) c.day: (math.log(hrv), typedKind),
  }, today),
  BaselineSignal.nightHr: baselineOfValues(BaselineSignal.nightHr, {
    for (final c in checkIns)
      if (c.restingHr case final hr?) c.day: (hr.toDouble(), typedKind),
  }, today),
};
