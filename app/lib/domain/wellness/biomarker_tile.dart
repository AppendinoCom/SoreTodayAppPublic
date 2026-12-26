import '../week_plan/calendar_day.dart';
import 'baseline.dart';
import 'biomarker_rules.dart';
import 'biomarkers.dart';

/// One tile of the Biomarkers section (docs/WELLNESS.md part 8): the
/// latest value, the 7-day average, and the mark against the normal
/// range.
class BiomarkerTile {
  const BiomarkerTile({
    required this.marker,
    required this.latest,
    this.average,
    this.range,
    this.mark,
    this.baseline,
    this.needed,
  });

  final Biomarker marker;

  /// The latest value on or before the day looked at.
  final MarkerValue latest;

  /// The mean of the values of the same kind in the
  /// [BiomarkerRules.averageDays] days up to the day looked at; `null`
  /// with none in them.
  final double? average;

  /// The normal range as it stood on the latest value's day; `null`
  /// without one (no baseline yet, or a marker without a range).
  final MarkerRange? range;

  /// The latest value against [range].
  final MarkerMark? mark;

  /// The baseline behind [range], for the markers that have one: it says
  /// how many nights it has while it has no range yet.
  final Baseline? baseline;

  /// For time asleep: the minutes of sleep needed that night.
  final double? needed;

  double get value => latest.value;
  CalendarDay get day => latest.day;
}

/// The tile of [marker] for [on]; `null` without any value up to it.
BiomarkerTile? biomarkerTileOf(
  Biomarker marker,
  BiomarkerInputs inputs,
  CalendarDay on,
) {
  final values = markerValuesOf(marker, inputs);
  final latest = latestOn(values, on);
  if (latest == null) return null;
  final series = [
    for (final v in sameKind(values, latest))
      if (!v.day.isAfter(on)) v,
  ];
  final from = on.addDays(1 - BiomarkerRules.averageDays);
  final average = marker == Biomarker.bodyWeight
      ? null
      : meanOf([
          for (final v in series)
            if (!v.day.isBefore(from)) v.value,
        ]);
  final range = markerRangeOn(marker, series, inputs, latest.day);
  return BiomarkerTile(
    marker: marker,
    latest: latest,
    average: average,
    range: range,
    mark: markOf(marker, latest.value, range),
    baseline: markerBaseline(marker, series, latest.day),
    needed: marker == Biomarker.timeAsleep
        ? inputs.sleep.neededAfter(latest.day.addDays(-1)).exact
        : null,
  );
}

/// The tiles for [on], in the order of [Biomarker]; a marker without any
/// value up to [on] has none.
List<BiomarkerTile> biomarkerTilesOf(
  BiomarkerInputs inputs,
  CalendarDay on,
) => [
  for (final marker in Biomarker.values) ?biomarkerTileOf(marker, inputs, on),
];
