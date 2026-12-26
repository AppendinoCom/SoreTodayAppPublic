import 'package:intl/intl.dart';

import '../../../domain/settings/weight_unit.dart';
import '../../../domain/wellness/biomarker_tile.dart';
import '../../../domain/wellness/biomarkers.dart';
import '../../../domain/wellness/wellness_day.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../body_weight/body_weight.dart' show bodyWeightLabel;
import '../wellness_text.dart';

/// The short name on a tile. A typed heart rate is a resting one.
String markerName(
  AppLocalizations l10n,
  Biomarker marker, {
  bool typed = false,
}) => switch (marker) {
  Biomarker.hrv => l10n.wlHrv,
  Biomarker.nightHr => typed ? l10n.bmRestingHr : l10n.wlNightHr,
  Biomarker.breathing => l10n.wlBreathing,
  Biomarker.spo2 => l10n.wlSpo2,
  Biomarker.temperature => l10n.wlTemperature,
  Biomarker.timeAsleep => l10n.wlTimeAsleep,
  Biomarker.bodyWeight => l10n.wlBodyWeight,
  Biomarker.vo2max => l10n.wlVo2max,
  Biomarker.steps => l10n.wlSteps,
  Biomarker.activeEnergy => l10n.wlActiveEnergy,
};

/// The title of a trend page.
String markerTitle(AppLocalizations l10n, MarkerValue? latest, Biomarker m) =>
    switch (m) {
      Biomarker.hrv => l10n.bmHrvTitle,
      Biomarker.breathing => l10n.bmBreathingTitle,
      _ => markerName(l10n, m, typed: latest?.source == MarkerSource.typed),
    };

/// The small label at a tile's corner: how HRV was measured, or that a
/// value was typed or a night logged; `null` for none.
String? markerKindLabel(AppLocalizations l10n, MarkerValue latest) =>
    switch ((latest.source, latest.kind)) {
      (MarkerSource.typed, _) => l10n.bmTyped,
      (MarkerSource.logged, _) => l10n.bmLogged,
      (_, final kind?) when kind == HrvKind.sdnn.name => 'SDNN',
      (_, final kind?) when kind == HrvKind.rmssd.name => 'RMSSD',
      _ => null,
    };

/// The line under a trend page's title: what the values are.
String markerSubtitle(AppLocalizations l10n, Biomarker m, MarkerValue? latest) {
  final source = latest?.source;
  if (source == MarkerSource.typed) return l10n.bmFromCheckIn;
  final kind = latest?.kind;
  return switch (m) {
    Biomarker.hrv when kind == HrvKind.rmssd.name => l10n.bmSubHrv('RMSSD'),
    Biomarker.hrv => l10n.bmSubHrv('SDNN'),
    Biomarker.nightHr when kind == RestingKind.store.name => l10n.bmSubResting,
    Biomarker.nightHr ||
    Biomarker.breathing ||
    Biomarker.spo2 => l10n.bmSubNight,
    Biomarker.temperature when kind == TemperatureKind.deviation.name =>
      l10n.bmSubTemperatureDeviation,
    Biomarker.temperature => l10n.bmSubNight,
    Biomarker.timeAsleep => l10n.bmSubAsleep,
    Biomarker.vo2max ||
    Biomarker.steps ||
    Biomarker.activeEnergy => l10n.bmSubHealthStore,
    Biomarker.bodyWeight => l10n.wlBodyWeight,
  };
}

/// The two sentences of a trend page's *i*.
String markerAbout(AppLocalizations l10n, Biomarker m) => switch (m) {
  Biomarker.hrv => l10n.bmAboutHrv,
  Biomarker.nightHr => l10n.bmAboutNightHr,
  Biomarker.breathing => l10n.bmAboutBreathing,
  Biomarker.spo2 => l10n.bmAboutSpo2,
  Biomarker.temperature => l10n.bmAboutTemperature,
  Biomarker.timeAsleep => l10n.bmAboutAsleep,
  Biomarker.vo2max => l10n.bmAboutVo2max,
  Biomarker.steps => l10n.bmAboutSteps,
  Biomarker.activeEnergy => l10n.bmAboutActiveEnergy,
  Biomarker.bodyWeight => '',
};

/// A value as a number and its unit; units are symbols, the same in every
/// language. [temperatureKind] signs a deviation.
(String, String) markerValueText(
  AppLocalizations l10n,
  Biomarker marker,
  double v, {
  String? kind,
  WeightUnit unit = WeightUnit.kg,
}) {
  String fixed(String pattern) =>
      NumberFormat(pattern, l10n.localeName).format(v);
  return switch (marker) {
    Biomarker.hrv => (fixed('0'), 'ms'),
    Biomarker.nightHr => (fixed('0'), 'bpm'),
    Biomarker.breathing => (fixed('0.0'), '/min'),
    Biomarker.spo2 => (fixed('0'), '%'),
    Biomarker.temperature =>
      kind == TemperatureKind.deviation.name
          ? (signedText(l10n, v), '°C')
          : (fixed('0.0'), '°C'),
    Biomarker.timeAsleep => (durationText(l10n, v.round()), ''),
    Biomarker.bodyWeight => (bodyWeightLabel(l10n, unit, v), ''),
    Biomarker.vo2max => (fixed('0.0'), 'ml/kg/min'),
    Biomarker.steps => (fixed('#,##0'), ''),
    Biomarker.activeEnergy => (fixed('#,##0'), 'kcal'),
  };
}

/// A value with its unit, as one string: `51 ms`, `7 h 12 min`.
String markerAmount(
  AppLocalizations l10n,
  Biomarker marker,
  double v, {
  String? kind,
}) {
  final (number, unit) = markerValueText(l10n, marker, v, kind: kind);
  return unit.isEmpty ? number : '$number $unit';
}

/// `+0.1`, `−0.2`; what rounds to nothing has no sign: `0.0`.
String signedText(AppLocalizations l10n, double v) {
  final number = NumberFormat('0.0', l10n.localeName);
  final text = number.format(v.abs());
  if (text == number.format(0)) return text;
  return '${v >= 0 ? '+' : '−'}$text';
}

String _unsigned(String text) => text.replaceFirst(RegExp('^[+−]'), '');

/// A number alone, without unit, for a range or a chart axis.
String markerNumber(
  AppLocalizations l10n,
  Biomarker m,
  double v,
  String? kind,
) => markerValueText(l10n, m, v, kind: kind).$1;

/// The normal range as text: `42–60`, `±0.2` for a deviation around 0.
String rangeText(AppLocalizations l10n, BiomarkerTile tile) {
  final range = tile.range!;
  final kind = tile.latest.kind;
  if (tile.marker == Biomarker.temperature &&
      kind == TemperatureKind.deviation.name) {
    final low = signedText(l10n, range.low);
    final high = signedText(l10n, range.high);
    if (_unsigned(low) == _unsigned(high) && low != high) {
      return '±${_unsigned(high)}';
    }
    return '$low – $high';
  }
  return '${markerNumber(l10n, tile.marker, range.low, kind)}–'
      '${markerNumber(l10n, tile.marker, range.high, kind)}';
}

/// The line at the foot of a tile: the 7-day average, then the normal
/// range, sleep needed or how far the normal has come.
String tileCaption(AppLocalizations l10n, BiomarkerTile tile) {
  final kind = tile.latest.kind;
  final average = tile.average;
  final parts = <String>[
    if (average != null)
      l10n.bmSevenDay(markerNumber(l10n, tile.marker, average, kind)),
  ];
  final needed = tile.needed;
  final baseline = tile.baseline;
  if (needed != null) {
    parts.add(l10n.bmNeeded(durationText(l10n, needed.round())));
  } else if (tile.range != null) {
    parts.add(l10n.bmNormal(rangeText(l10n, tile)));
  } else if (baseline != null) {
    parts.add(l10n.bmNoNormalYet(baseline.nights));
  }
  return parts.join(' · ');
}
