import '../../week_plan/calendar_day.dart';
import '../biological_age.dart';
import '../biomarker_tile.dart';
import '../biomarkers.dart';
import '../wellness_trends.dart';
import 'snapshot_inputs.dart';

/// The biomarker tiles of [day], by marker: the latest value up to it, its
/// 7-day average and its normal range. Body weight stays out: it is not
/// read from the stored days and has its own log.
Map<String, Object?> markerDetails(SnapshotInputs inputs, CalendarDay day) {
  final from = BiomarkerInputs(sleep: inputs.history.sleep);
  return {
    for (final tile in biomarkerTilesOf(from, day))
      tile.marker.name: _tile(tile, day),
  };
}

Map<String, Object?> _tile(BiomarkerTile tile, CalendarDay day) {
  final baseline = tile.baseline;
  return {
    'value': brief(tile.value),
    // Only when it is an earlier day's: the latest there is.
    if (tile.day != day) 'day': tile.day.toIso(),
    'kind': ?tile.latest.kind,
    if (tile.latest.source != MarkerSource.measured)
      'from': tile.latest.source.name,
    if (tile.average case final average?) 'average': brief(average),
    ...rangeEntries(tile.range),
    'mark': ?tile.mark?.name,
    if (baseline != null && !baseline.exists) 'nights': baseline.nights,
    if (tile.needed case final needed?) 'needed': brief(needed),
  };
}

/// The normal band of the Readiness and Sleep scores as it stood on [day].
Map<String, Object?> scoreNormals(SnapshotInputs inputs, CalendarDay day) {
  final history = inputs.history;
  final scores = <String, int? Function(CalendarDay day)>{
    'readiness': history.scoreOn,
    'sleep': (day) => history.sleepOn(day).score,
  };
  // On the day itself, and with the day counted: what a range that ends
  // on it shows.
  Map<String, Object?> on(CalendarDay day) => {
    for (final MapEntry(key: name, value: scoreOn) in scores.entries)
      if (scoreNormalOn({
            for (var back = 1; back <= TrendRules.normalDays; back++)
              day.addDays(-back): ?scoreOn(day.addDays(-back))?.toDouble(),
          }, day)
          case final range?)
        name: rangeEntries(range),
  };
  final after = on(day.addDays(1));
  return {...on(day), if (after.isNotEmpty) 'after': after};
}

/// The biological age on [day] and what moves it.
Map<String, Object?> ageDetails(SnapshotInputs inputs, CalendarDay day) {
  final sleep = inputs.history.sleep;
  final loads = inputs.history.loads;
  final result = biologicalAgeOf(
    ageHabitsOf(
      sleep: sleep,
      on: day,
      trainingMinutes: (d) => inputs.trainingMinutes[d] ?? 0,
      lifted: (d) => (loads[d]?.lifting ?? 0) > 0,
      birthYear: sleep.birthYear,
    ),
  );
  final years = result.years;
  return {
    'missing': ?result.missing?.name,
    'age': ?result.age,
    'estimate': ?result.estimate,
    if (years != null) 'years': brief(years),
    'nights': result.habits.sleepNights,
    'heartDays': result.habits.heartDays,
    'checkIns': result.habits.checkIns,
    'factors': [
      for (final factor in result.factors)
        {
          'factor': factor.kind.name,
          'years': factor.years,
          'input': brief(factor.input),
          if (factor.expected case final expected?) 'expected': brief(expected),
        },
    ],
    if (result.leftOut.isNotEmpty)
      'leftOut': [for (final kind in result.leftOut) kind.name],
  };
}
