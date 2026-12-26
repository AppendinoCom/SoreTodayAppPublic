import 'csv_table.dart';
import 'foreign_history.dart';
import 'foreign_reader.dart';
import 'foreign_values.dart';

/// FitNotes' CSV export, one row per set and one workout per day. The
/// Android app writes
///
/// `Date, Exercise, Category, Weight, Weight Unit, Reps, Distance,
/// Distance Unit, Time, Comment`
///
/// (older versions `Weight (kgs)` or `Weight (lbs)` without a unit
/// column); FitNotes 2 on iOS writes
///
/// `Date, Exercise, Category, Weight (kg), Weight (lbs), Reps, Distance,
/// Distance Unit, Time, Notes, Kind`
///
/// where `Kind` tells warm-ups and drop sets from working sets. Neither
/// has a workout title or a duration.
ForeignHistory readFitNotes(
  CsvTable table, {
  required ForeignWeightUnit assumedUnit,
}) {
  const format = ForeignFormat.fitNotes;
  requireColumns(format, table, const [
    ['Date'],
    ['Exercise'],
    ['Category'],
    ['Reps'],
  ]);
  final weights = _Weights.of(table, assumedUnit);
  final collector = WorkoutCollector();
  for (final row in table.rows) {
    String cell(String name) => table.cell(row, name);
    final day = momentOf(cell('Date'));
    final name = textOf(cell('Exercise'));
    final set = _set(cell, weights);
    if (day == null || name == null || set.isEmpty) {
      collector.skippedRows++;
      continue;
    }
    final date = cell('Date').split(RegExp('[ T]')).first;
    final workout = collector.workout(
      date,
      () => ForeignWorkout(key: 'fitnotes|$date', startedAt: day),
    );
    workout.exercise(name, category: textOf(cell('Category'))).sets.add(set);
  }
  return ForeignHistory(
    format: format,
    workouts: collector.workouts,
    weightUnit: weights.unit,
    isUnitStated: weights.isStated,
    skippedRows: collector.skippedRows,
  );
}

/// Where a row's weight is and which unit it is in.
class _Weights {
  const _Weights(this._table, this.unit, {required this.isStated});

  factory _Weights.of(CsvTable table, ForeignWeightUnit assumed) {
    if (table.firstOf(const ['Weight (kg)', 'Weight (kgs)']) != null) {
      return _Weights(table, ForeignWeightUnit.kg, isStated: true);
    }
    if (table.firstOf(const ['Weight (lbs)', 'Weight (lb)']) != null) {
      return _Weights(table, ForeignWeightUnit.lb, isStated: true);
    }
    return _Weights(table, assumed, isStated: table.has('Weight Unit'));
  }

  final CsvTable _table;

  /// The unit of the file as a whole: of its first weight column, or the
  /// assumed one when every row names its own.
  final ForeignWeightUnit unit;
  final bool isStated;

  /// The weight of a row in kilograms, by its own unit where it has one.
  double? rowKilograms(String Function(String) cell) {
    for (final column in const ['Weight (kg)', 'Weight (kgs)']) {
      final value = kilogramsOf(cell(column), ForeignWeightUnit.kg);
      if (value != null) return value;
    }
    for (final column in const ['Weight (lbs)', 'Weight (lb)']) {
      final value = kilogramsOf(cell(column), ForeignWeightUnit.lb);
      if (value != null) return value;
    }
    if (!_table.has('Weight')) return null;
    final rowUnit = weightUnitOf(cell('Weight Unit')) ?? unit;
    return kilogramsOf(cell('Weight'), rowUnit);
  }
}

ForeignSet _set(String Function(String) cell, _Weights weights) {
  final kind = cell('Kind').toLowerCase();
  final isWarmup = kind.contains('warm');
  return ForeignSet(
    kind: isWarmup
        ? ForeignSetKind.warmup
        : kind.contains('drop')
        ? ForeignSetKind.drop
        : ForeignSetKind.working,
    weightKg: weights.rowKilograms(cell),
    reps: countOf(cell('Reps')),
    seconds: secondsOf(cell('Time')),
    meters: metersOf(cell('Distance'), cell('Distance Unit')),
    toFailure: kind.contains('fail'),
    note: textOf(cell('Comment')) ?? textOf(cell('Notes')),
  );
}
