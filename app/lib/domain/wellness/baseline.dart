import 'dart:math' as math;

import '../week_plan/calendar_day.dart';
import 'wellness_day.dart';
import 'wellness_rules.dart';

/// The night signals with a personal normal (docs/WELLNESS.md §1.5).
enum BaselineSignal {
  /// On the natural log of the value.
  hrv(floor: sdFloorLnHrv, learning: sdLearningLnHrv),
  nightHr(floor: sdFloorHeartRate, learning: sdLearningHeartRate),
  respiratoryRate(floor: sdFloorRespiratoryRate),
  spo2(floor: sdFloorSpo2),
  temperature(floor: sdFloorTemperature);

  const BaselineSignal({required this.floor, double? learning})
    : learning = learning ?? floor;

  /// The lowest standard deviation, always.
  final double floor;

  /// The lowest standard deviation while learning.
  final double learning;

  /// Whether a higher value is the worse one (heart rate, breathing,
  /// temperature); for HRV and SpO₂ a lower one is.
  bool get higherIsWorse => switch (this) {
    hrv || spo2 => false,
    nightHr || respiratoryRate || temperature => true,
  };
}

enum BaselineState {
  /// Fewer than [baselineMinimumNights] valid nights: the value is shown
  /// plainly.
  none,

  /// [baselineMinimumNights] to [baselineReadyNights] − 1: "Learning your
  /// normal".
  learning,
  ready,
}

/// Where the last days stand against the normal.
enum Trend { below, normal, above }

/// A lifter's normal of one signal.
class Baseline {
  const Baseline({
    required this.signal,
    required this.state,
    required this.nights,
    this.mean,
    this.sd,
    this.kind,
    this.trend,
  });

  final BaselineSignal signal;
  final BaselineState state;

  /// The valid nights in the window.
  final int nights;

  /// Mean and standard deviation, on the log scale for HRV; `null` without
  /// a baseline.
  final double? mean;
  final double? sd;

  /// The kind of value the baseline is of: an `HrvKind`, a `RestingKind`
  /// or a `TemperatureKind` name; `null` for the other signals.
  final String? kind;

  /// The last [trendDays] days against the normal; `null` without a
  /// baseline or without values in those days.
  final Trend? trend;

  bool get exists => state != BaselineState.none;

  /// The normal range, `mean ± 1 sd`, in the signal's own unit
  /// (milliseconds for HRV).
  ({double low, double high})? get normalRange {
    final mean = this.mean;
    final sd = this.sd;
    if (mean == null || sd == null) return null;
    return signal == BaselineSignal.hrv
        ? (low: math.exp(mean - sd), high: math.exp(mean + sd))
        : (low: mean - sd, high: mean + sd);
  }
}

/// The value of [signal] on [day] on the baseline's scale, with its kind.
(double, String?)? signalValue(BaselineSignal signal, WellnessDay day) =>
    switch (signal) {
      BaselineSignal.hrv => switch ((day.hrv, day.hrvKind)) {
        (final hrv?, final kind?) when hrv > 0 => (math.log(hrv), kind.name),
        _ => null,
      },
      BaselineSignal.nightHr => switch ((day.nightHr, day.restingKind)) {
        (final rate?, final kind?) => (rate, kind.name),
        _ => null,
      },
      BaselineSignal.respiratoryRate => _plain(day.respiratoryRate),
      BaselineSignal.spo2 => _plain(day.spo2),
      BaselineSignal.temperature => switch ((
        day.temperature,
        day.temperatureKind,
      )) {
        (final value?, final kind?) => (value, kind.name),
        _ => null,
      },
    };

(double, String?)? _plain(double? value) =>
    value == null ? null : (value, null);

/// The baseline of [signal] for [today] from [days]: the
/// [baselineWindowDays] days before today, today left out, of the same kind
/// as today's value (or the latest value's, when today has none).
Baseline baselineOf(
  BaselineSignal signal,
  Iterable<WellnessDay> days,
  CalendarDay today,
) {
  final values = <CalendarDay, (double, String?)>{
    for (final day in days) day.day: ?signalValue(signal, day),
  };
  return baselineOfValues(signal, values, today);
}

/// The baseline of [signal] for [today] from [values] on the baseline's
/// scale (the log of HRV) with their kind, by day: what [baselineOf] does
/// for stored days, and what a typed signal (docs/WELLNESS.md §3.1) uses
/// with values of its own.
Baseline baselineOfValues(
  BaselineSignal signal,
  Map<CalendarDay, (double, String?)> values,
  CalendarDay today,
) {
  final kind = _kindFor(values, today);
  final window = [
    for (final MapEntry(key: day, value: (value, valueKind)) in values.entries)
      if (day.isBefore(today) &&
          !day.isBefore(today.addDays(-baselineWindowDays)) &&
          valueKind == kind)
        value,
  ];
  final nights = window.length;
  if (nights < baselineMinimumNights) {
    return Baseline(
      signal: signal,
      state: BaselineState.none,
      nights: nights,
      kind: kind,
    );
  }
  final state = nights >= baselineReadyNights
      ? BaselineState.ready
      : BaselineState.learning;
  final mean = window.reduce((a, b) => a + b) / nights;
  final variance =
      window.fold(0.0, (sum, v) => sum + (v - mean) * (v - mean)) /
      (nights - 1);
  final floor = state == BaselineState.learning
      ? signal.learning
      : signal.floor;
  final sd = math.max(math.sqrt(variance), floor);
  final recent = [
    for (final MapEntry(key: day, value: (value, valueKind)) in values.entries)
      if (!day.isAfter(today) &&
          day.isAfter(today.addDays(-trendDays)) &&
          valueKind == kind)
        value,
  ];
  return Baseline(
    signal: signal,
    state: state,
    nights: nights,
    mean: mean,
    sd: sd,
    kind: kind,
    trend: recent.isEmpty
        ? null
        : _trend(recent.reduce((a, b) => a + b) / recent.length, mean, sd),
  );
}

/// Today's kind of value, else the latest kind before today.
String? _kindFor(
  Map<CalendarDay, (double, String?)> values,
  CalendarDay today,
) {
  if (values[today] case (_, final kind)) return kind;
  CalendarDay? latest;
  for (final day in values.keys) {
    if (day.isBefore(today) && (latest == null || day.isAfter(latest))) {
      latest = day;
    }
  }
  return latest == null ? null : values[latest]!.$2;
}

Trend _trend(double recent, double mean, double sd) {
  if (recent < mean - trendThresholdSd * sd) return Trend.below;
  if (recent > mean + trendThresholdSd * sd) return Trend.above;
  return Trend.normal;
}

/// Every signal's baseline for [today].
Map<BaselineSignal, Baseline> baselinesOf(
  Iterable<WellnessDay> days,
  CalendarDay today,
) => {
  for (final signal in BaselineSignal.values)
    signal: baselineOf(signal, days, today),
};
