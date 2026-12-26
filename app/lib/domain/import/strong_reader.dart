import 'csv_table.dart';
import 'foreign_history.dart';
import 'foreign_reader.dart';
import 'foreign_values.dart';

/// Strong's "Export data" file, one row per set. Older apps write
///
/// `Date, Workout Name, Duration, Exercise Name, Set Order, Weight, Reps,
/// Distance, Seconds, Notes, Workout Notes, RPE`
///
/// with weights and distances in the lifter's units and the duration as
/// `1h 5m`; newer ones separate with semicolons, number the workouts and
/// name the units:
///
/// `Workout #; Date; Workout Name; Duration (sec); Exercise Name;
/// Set Order; Weight (kg); Reps; RPE; Distance (meters); Seconds; Notes;
/// Workout Notes`
///
/// `Set Order` is the set's number, `W` for a warm-up, `D` for a drop set
/// and `F` for a set to failure. Rows that are no set (`Rest Timer`,
/// `Note`) only bring their note.
ForeignHistory readStrong(
  CsvTable table, {
  required ForeignWeightUnit assumedUnit,
}) {
  const format = ForeignFormat.strong;
  requireColumns(format, table, const [
    ['Date'],
    ['Exercise Name'],
    ['Set Order'],
    ['Weight', 'Weight (kg)', 'Weight (lbs)'],
    ['Reps'],
  ]);
  final columns = _StrongColumns.of(table, assumedUnit);
  final collector = WorkoutCollector();
  for (final row in table.rows) {
    String cell(String name) => table.cell(row, name);
    final started = momentOf(cell('Date'));
    final name = textOf(cell('Exercise Name'));
    if (started == null || name == null) {
      collector.skippedRows++;
      continue;
    }
    final workout = collector.workout(
      _keyOf(cell),
      () => _workout(cell, started),
    );
    final set = _set(cell, columns);
    final note = textOf(cell('Notes'));
    if (set == null) {
      if (note != null) workout.exercise(name).note ??= note;
      if (note == null) collector.skippedRows++;
      continue;
    }
    workout.exercise(name).sets.add(set);
  }
  return ForeignHistory(
    format: format,
    workouts: collector.workouts,
    weightUnit: columns.weightUnit,
    isUnitStated: columns.isUnitStated,
    skippedRows: collector.skippedRows,
  );
}

/// Which columns of the two shapes the file has.
class _StrongColumns {
  const _StrongColumns({
    required this.weight,
    required this.weightUnit,
    required this.isUnitStated,
    required this.distance,
    required this.distanceUnit,
  });

  factory _StrongColumns.of(CsvTable table, ForeignWeightUnit assumed) {
    final weight = table.firstOf(const [
      'Weight (kg)',
      'Weight (lbs)',
      'Weight',
    ])!;
    final stated = weightUnitOf(weight);
    final unit = stated ?? assumed;
    final distance =
        table.firstOf(const [
          'Distance (meters)',
          'Distance (km)',
          'Distance (mi)',
          'Distance (miles)',
          'Distance',
        ]) ??
        'Distance';
    final named = RegExp(r'\((\w+)\)').firstMatch(distance)?.group(1);
    return _StrongColumns(
      weight: weight,
      weightUnit: unit,
      isUnitStated: stated != null,
      distance: distance,
      // Without a unit in the name, distances are in the lifter's units.
      distanceUnit: named ?? (unit == ForeignWeightUnit.lb ? 'miles' : 'km'),
    );
  }

  final String weight;
  final ForeignWeightUnit weightUnit;
  final bool isUnitStated;
  final String distance;
  final String distanceUnit;
}

String _keyOf(String Function(String) cell) {
  final number = cell('Workout #');
  return number.isNotEmpty
      ? '#$number|${cell('Date')}'
      : '${cell('Date')}|${cell('Workout Name')}';
}

ForeignWorkout _workout(String Function(String) cell, DateTime started) {
  final seconds = cell('Duration (sec)').isNotEmpty
      ? secondsOf(cell('Duration (sec)'))
      : secondsOf(cell('Duration'));
  return ForeignWorkout(
    key: 'strong|${cell('Date')}|${cell('Workout Name')}',
    startedAt: started,
    title: textOf(cell('Workout Name')),
    endedAt: seconds == null ? null : started.add(Duration(seconds: seconds)),
    note: textOf(cell('Workout Notes')),
  );
}

/// The set of a row, or `null` for a row that is no set.
ForeignSet? _set(String Function(String) cell, _StrongColumns columns) {
  final order = cell('Set Order').toUpperCase();
  final kind = switch (order) {
    'W' => ForeignSetKind.warmup,
    'D' => ForeignSetKind.drop,
    'F' => ForeignSetKind.working,
    _ when int.tryParse(order) != null => ForeignSetKind.working,
    _ => null,
  };
  if (kind == null) return null;
  final isWarmup = kind == ForeignSetKind.warmup;
  final set = ForeignSet(
    kind: kind,
    weightKg: kilogramsOf(cell(columns.weight), columns.weightUnit),
    reps: countOf(cell('Reps')),
    seconds: countOf(cell('Seconds')),
    meters: metersOf(cell(columns.distance), columns.distanceUnit),
    rpe: isWarmup ? null : effortOf(cell('RPE'), zeroIsRating: false),
    toFailure: order == 'F',
    note: textOf(cell('Notes')),
  );
  return set.isEmpty ? null : set;
}
