import 'dart:math' as math;

import 'package:collection/collection.dart';

import '../body_weight/body_weight.dart';
import '../week_plan/calendar_day.dart';
import 'baseline.dart';
import 'biomarker_rules.dart';
import 'readiness.dart' show typedKind;
import 'sleep_day.dart';

/// The biomarkers of part 8 (docs/WELLNESS.md), in the board's order:
/// HRV and heart rate first, because Readiness is made of them.
enum Biomarker {
  hrv(BaselineSignal.hrv),
  nightHr(BaselineSignal.nightHr),
  breathing(BaselineSignal.respiratoryRate),
  spo2(BaselineSignal.spo2),
  temperature(BaselineSignal.temperature),
  timeAsleep(null),
  bodyWeight(null),
  vo2max(null),
  steps(null),
  activeEnergy(null);

  const Biomarker(this.signal);

  /// The signal whose baseline (§1.5) is the normal range; `null` for the
  /// markers without one.
  final BaselineSignal? signal;

  /// Whether the marker has a range to mark against: a baseline, or for
  /// time asleep sleep needed.
  bool get hasRange => signal != null || this == timeAsleep;

  /// Whether the marker has a trend page. Body weight keeps its own page.
  bool get hasTrend => this != bodyWeight;
}

/// Where a value came from.
enum MarkerSource {
  /// The health store (§1.3) or the app's own log.
  measured,

  /// A heart value typed into the check-in (§6.1).
  typed,

  /// A night logged in the check-in (§2.5).
  logged,
}

/// One value of a marker on a day.
class MarkerValue {
  const MarkerValue({
    required this.day,
    required this.value,
    this.kind,
    this.source = MarkerSource.measured,
  });

  final CalendarDay day;

  /// In the marker's own unit: ms, bpm, breaths a minute, %, °C, minutes
  /// asleep, kg, ml/kg/min, steps, kcal.
  final double value;

  /// The kind the baseline keeps apart: an `HrvKind`, a `RestingKind` or a
  /// `TemperatureKind` name, or [typedKind]; `null` for the rest.
  final String? kind;
  final MarkerSource source;
}

/// What the biomarkers are read from: the stored days, the check-ins and
/// sleep needed (all in [sleep]), and the weigh-ins.
class BiomarkerInputs {
  const BiomarkerInputs({required this.sleep, this.weighIns = const []});

  final SleepInputs sleep;

  /// Oldest first.
  final List<WeighIn> weighIns;
}

/// A normal range on a day, `mean ± 1 sd` of the baseline (§1.5) or the
/// band of sleep needed.
typedef MarkerRange = ({double low, double high});

/// Every value of [marker] in [inputs], oldest first. A watch value wins
/// over one typed into the check-in, as a measured night wins over a
/// logged one.
List<MarkerValue> markerValuesOf(Biomarker marker, BiomarkerInputs inputs) {
  if (marker == Biomarker.bodyWeight) {
    return [
      for (final w in inputs.weighIns)
        MarkerValue(day: w.day, value: w.kilograms),
    ];
  }
  final sleep = inputs.sleep;
  final days = {...sleep.days.keys, ...sleep.checkIns.keys}.toList()..sort();
  return [for (final day in days) ?_valueOn(marker, inputs, day)];
}

MarkerValue? _valueOn(
  Biomarker marker,
  BiomarkerInputs inputs,
  CalendarDay on,
) {
  final day = inputs.sleep.days[on];
  final checkIn = inputs.sleep.checkIns[on];
  MarkerValue? of(num? value, [String? kind]) => value == null
      ? null
      : MarkerValue(day: on, value: value.toDouble(), kind: kind);
  MarkerValue? typed(num? value) => value == null
      ? null
      : MarkerValue(
          day: on,
          value: value.toDouble(),
          kind: typedKind,
          source: MarkerSource.typed,
        );
  return switch (marker) {
    Biomarker.hrv =>
      of(day?.hrv, day?.hrvKind?.name) ??
          typed(switch (checkIn?.hrv) {
            final hrv? when hrv > 0 => hrv,
            _ => null,
          }),
    Biomarker.nightHr =>
      of(day?.nightHr, day?.restingKind?.name) ?? typed(checkIn?.restingHr),
    Biomarker.breathing => of(day?.respiratoryRate),
    Biomarker.spo2 => of(day?.spo2),
    Biomarker.temperature => of(day?.temperature, day?.temperatureKind?.name),
    Biomarker.timeAsleep => switch (sleepNightOf(day, checkIn)) {
      null => null,
      final night => MarkerValue(
        day: on,
        value: night.asleepMinutes.toDouble(),
        source: night is LoggedNight
            ? MarkerSource.logged
            : MarkerSource.measured,
      ),
    },
    Biomarker.vo2max => of(day?.vo2max),
    Biomarker.steps => of(day?.steps),
    Biomarker.activeEnergy => of(day?.activeEnergy),
    Biomarker.bodyWeight => null,
  };
}

/// The values of [values] of the same kind as [latest]: a baseline never
/// mixes kinds, so neither do the average and the chart.
List<MarkerValue> sameKind(List<MarkerValue> values, MarkerValue latest) => [
  for (final v in values)
    if (v.kind == latest.kind) v,
];

/// The latest value on or before [on]; `null` without one.
MarkerValue? latestOn(List<MarkerValue> values, CalendarDay on) =>
    values.lastWhereOrNull((v) => !v.day.isAfter(on));

/// The baseline of [marker] on [day] from [series], all of one kind;
/// `null` for a marker without one.
Baseline? markerBaseline(
  Biomarker marker,
  List<MarkerValue> series,
  CalendarDay day,
) {
  final signal = marker.signal;
  if (signal == null) return null;
  return baselineOfValues(signal, {
    for (final v in series)
      if (signal != BaselineSignal.hrv || v.value > 0)
        v.day: (
          signal == BaselineSignal.hrv ? math.log(v.value) : v.value,
          v.kind,
        ),
  }, day);
}

/// The normal range of [marker] as it stood on [day]: the baseline of the
/// days before it (§1.5), or for time asleep the band of the night's sleep
/// needed. `null` without one.
MarkerRange? markerRangeOn(
  Biomarker marker,
  List<MarkerValue> series,
  BiomarkerInputs inputs,
  CalendarDay day,
) {
  if (marker == Biomarker.timeAsleep) {
    final needed = inputs.sleep.neededAfter(day.addDays(-1)).exact;
    return (
      low: needed * BiomarkerRules.sleepMarkedUnder,
      high: needed * BiomarkerRules.sleepBandTop,
    );
  }
  return markerBaseline(marker, series, day)?.normalRange;
}

/// How a value stands against its range.
enum MarkerMark {
  /// Outside the range on the side that is worse: lower HRV, SpO₂ and time
  /// asleep; higher heart rate, breathing and temperature.
  worse,

  /// Outside on the other side.
  better,
}

/// [value] of [marker] against [range]; `null` inside it. Time asleep is
/// marked only under 90 % of sleep needed, never above.
MarkerMark? markOf(Biomarker marker, double value, MarkerRange? range) {
  if (range == null) return null;
  final below = value < range.low;
  final above = value > range.high;
  if (!below && !above) return null;
  if (marker == Biomarker.timeAsleep) return below ? MarkerMark.worse : null;
  final higherIsWorse = marker.signal?.higherIsWorse ?? false;
  return above == higherIsWorse ? MarkerMark.worse : MarkerMark.better;
}

/// The mean of [values]; `null` for none.
double? meanOf(Iterable<double> values) =>
    values.isEmpty ? null : values.sum / values.length;
