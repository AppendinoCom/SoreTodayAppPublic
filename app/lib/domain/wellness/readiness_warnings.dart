import 'baseline.dart';
import 'readiness_rules.dart';
import 'wellness_day.dart';

/// The signals that can take points off Readiness (docs/WELLNESS.md §3.1).
enum WarningSignal { breathing, temperature, spo2 }

/// One signal against its normal and the points it takes off: 0 while it
/// stays in range or leaves it the harmless way.
class ReadinessWarning {
  const ReadinessWarning({
    required this.signal,
    required this.value,
    required this.baseline,
    required this.pointsOff,
  });

  final WarningSignal signal;

  /// Breaths per minute, degrees (or a deviation), SpO₂ in percent.
  final double value;
  final Baseline baseline;

  /// Points off this signal takes, each held at its own most.
  final double pointsOff;

  bool get fired => pointsOff > 0;

  /// How far the value is from the mean, in the signal's unit; positive
  /// is above.
  double get fromMean => value - baseline.mean!;
}

/// The warnings of a morning: every signal with a value and a normal.
class Warnings {
  const Warnings(this.all);

  static const none = Warnings([]);

  final List<ReadinessWarning> all;

  /// Points off of all of them together, at most 15.
  double get total => all
      .fold(0.0, (sum, w) => sum + w.pointsOff)
      .clamp(0.0, ReadinessRules.warningsMost);

  /// How many take points off.
  int get fired => all.where((w) => w.fired).length;
}

/// The warnings of [day] against its [baselines]: breathing above normal,
/// temperature above it, SpO₂ under it.
Warnings warningsOf(WellnessDay? day, Map<BaselineSignal, Baseline> baselines) {
  if (day == null) return Warnings.none;
  return Warnings([
    ?_warning(
      WarningSignal.breathing,
      day.respiratoryRate,
      null,
      baselines[BaselineSignal.respiratoryRate],
      (value, mean, sd) =>
          ReadinessRules.breathingPerSd *
          ((value - mean) / sd - ReadinessRules.breathingFromSd),
      ReadinessRules.breathingMost,
    ),
    ?_warning(
      WarningSignal.temperature,
      day.temperature,
      day.temperatureKind?.name,
      baselines[BaselineSignal.temperature],
      (value, mean, _) =>
          ReadinessRules.temperaturePerDegree *
          (value - mean - ReadinessRules.temperatureFromDegrees),
      ReadinessRules.temperatureMost,
    ),
    ?_warning(
      WarningSignal.spo2,
      day.spo2,
      null,
      baselines[BaselineSignal.spo2],
      (value, mean, _) =>
          ReadinessRules.spo2PerPoint *
          (mean - value - ReadinessRules.spo2FromPoints),
      ReadinessRules.spo2Most,
    ),
  ]);
}

ReadinessWarning? _warning(
  WarningSignal signal,
  double? value,
  String? kind,
  Baseline? baseline,
  double Function(double value, double mean, double sd) off,
  double most,
) {
  if (value == null || baseline == null || !baseline.exists) return null;
  if (baseline.kind != kind) return null;
  final mean = baseline.mean;
  final sd = baseline.sd;
  if (mean == null || sd == null) return null;
  return ReadinessWarning(
    signal: signal,
    value: value,
    baseline: baseline,
    pointsOff: off(value, mean, sd).clamp(0.0, most),
  );
}
