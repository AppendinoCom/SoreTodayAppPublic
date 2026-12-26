import 'csv_table.dart';
import 'foreign_history.dart';
import 'foreign_reader.dart';
import 'foreign_values.dart';

/// Hevy's "Export workouts" file, one row per set:
///
/// `title, start_time, end_time, description, exercise_title, superset_id,
/// exercise_notes, set_index, set_type, weight_kg, reps, distance_km,
/// duration_seconds, rpe`
///
/// A lifter who uses pounds gets `weight_lbs` and `distance_miles`
/// instead. `set_type` is `normal`, `warmup`, `dropset` or `failure`.
ForeignHistory readHevy(CsvTable table) {
  const format = ForeignFormat.hevy;
  requireColumns(format, table, const [
    ['start_time'],
    ['exercise_title'],
    ['set_type'],
    ['weight_kg', 'weight_lbs'],
    ['reps'],
  ]);
  final inPounds = !table.has('weight_kg');
  final unit = inPounds ? ForeignWeightUnit.lb : ForeignWeightUnit.kg;
  final collector = WorkoutCollector();
  for (final row in table.rows) {
    String cell(String name) => table.cell(row, name);
    final started = momentOf(cell('start_time'));
    final name = textOf(cell('exercise_title'));
    final set = _set(cell, unit);
    if (started == null || name == null || set.isEmpty) {
      collector.skippedRows++;
      continue;
    }
    final title = textOf(cell('title'));
    final workout = collector.workout(
      '${cell('start_time')}|${title ?? ''}',
      () => ForeignWorkout(
        key: 'hevy|${cell('start_time')}|${title ?? ''}',
        startedAt: started,
        title: title,
        endedAt: momentOf(cell('end_time')),
        note: textOf(cell('description')),
      ),
    );
    final exercise = workout.exercise(name)
      ..note ??= textOf(cell('exercise_notes'));
    exercise.sets.add(set);
  }
  return ForeignHistory(
    format: format,
    workouts: collector.workouts,
    weightUnit: unit,
    isUnitStated: true,
    skippedRows: collector.skippedRows,
  );
}

ForeignSet _set(String Function(String) cell, ForeignWeightUnit unit) {
  final type = cell('set_type').toLowerCase();
  final kind = switch (type) {
    'warmup' || 'warm_up' || 'warm-up' => ForeignSetKind.warmup,
    'dropset' || 'drop_set' || 'drop' => ForeignSetKind.drop,
    _ => ForeignSetKind.working,
  };
  final isWarmup = kind == ForeignSetKind.warmup;
  return ForeignSet(
    kind: kind,
    weightKg: kilogramsOf(
      cell(unit == ForeignWeightUnit.kg ? 'weight_kg' : 'weight_lbs'),
      unit,
    ),
    reps: countOf(cell('reps')),
    seconds: countOf(cell('duration_seconds')),
    meters: cell('distance_km').isNotEmpty
        ? metersOf(cell('distance_km'), 'km')
        : metersOf(cell('distance_miles'), 'mi'),
    rpe: isWarmup ? null : effortOf(cell('rpe'), zeroIsRating: false),
    toFailure: type == 'failure',
  );
}
