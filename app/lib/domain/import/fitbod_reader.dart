import '../cardio/cardio_metrics.dart';
import 'csv_table.dart';
import 'foreign_history.dart';
import 'foreign_reader.dart';
import 'foreign_values.dart';

/// Fitbod's "Export Workout Data" file, one row per set:
///
/// `Date, Exercise, Reps, Weight(kg), Duration(s), Distance(m), Incline,
/// Resistance, isWarmup, Note, multiplier`
///
/// `Date` is when the workout began, in UTC (`2022-04-18 14:00:03 +0000`)
/// and the same on all its rows. Weights are in kilograms whatever the
/// lifter's unit, a dumbbell's is that of one; `multiplier` is what Fitbod
/// counts the volume by and is not needed. Notes are written without
/// quotes. The file has no name, end or effort of a workout.
///
/// Fitbod keeps every walk of Apple Health as a workout, often several a
/// day; those are the history's [ForeignHistory.walks].
ForeignHistory readFitbod(CsvTable table) {
  const format = ForeignFormat.fitbod;
  requireColumns(format, table, const [
    ['Date'],
    ['Exercise'],
    ['Reps'],
    ['Weight(kg)'],
    ['isWarmup'],
  ]);
  final collector = WorkoutCollector();
  for (final row in table.rows) {
    String cell(String name) => table.cell(row, name);
    final date = cell('Date');
    final started = momentOf(date);
    final name = textOf(cell('Exercise'));
    final note = textOf(table.unquotedCell(row, 'Note'));
    final set = name == null ? null : _set(name, note, cell);
    if (started == null || name == null || set == null || set.isEmpty) {
      collector.skippedRows++;
      continue;
    }
    collector
        .workout(
          date,
          () => ForeignWorkout(key: 'fitbod|$date', startedAt: started),
        )
        .exercise(name)
        .sets
        .add(set);
  }
  final workouts = collector.workouts;
  return ForeignHistory(
    format: format,
    workouts: workouts,
    weightUnit: ForeignWeightUnit.kg,
    isUnitStated: true,
    skippedRows: collector.skippedRows,
    walks: [
      for (final workout in workouts)
        if (workout.exercises.every((it) => it.name == 'Walking')) workout,
    ],
  );
}

ForeignSet _set(String name, String? note, String Function(String) cell) {
  final reps = countOf(cell('Reps'));
  final meters = metersOf(cell('Distance(m)'), 'm');
  // A swim has the lengths swum as its reps and the pool's as its distance.
  final laps = name == 'Swimming' && meters != null ? reps : null;
  final cardio = CardioMetrics(
    incline: _amountOf(cell('Incline')),
    level: _amountOf(cell('Resistance')),
    poolLength: laps == null ? null : meters?.round(),
    laps: laps,
  );
  return ForeignSet(
    kind: cell('isWarmup').toLowerCase() == 'true'
        ? ForeignSetKind.warmup
        : ForeignSetKind.working,
    weightKg: kilogramsOf(cell('Weight(kg)'), ForeignWeightUnit.kg),
    reps: laps == null ? reps : null,
    seconds: secondsOf(cell('Duration(s)')),
    meters: laps == null || meters == null
        ? meters
        : (meters * laps * 10).round() / 10,
    note: note,
    cardio: cardio.isEmpty ? null : cardio,
  );
}

/// A number above zero, which Fitbod writes where there is none.
double? _amountOf(String cell) {
  final value = numberOf(cell);
  return value == null || value <= 0 ? null : value;
}
