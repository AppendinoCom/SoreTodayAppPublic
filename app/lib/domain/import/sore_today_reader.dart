import '../cardio/cardio_metrics.dart';
import '../export/csv_columns.dart';
import 'csv_table.dart';
import 'foreign_history.dart';
import 'foreign_reader.dart';
import 'foreign_values.dart';

typedef _C = WorkoutColumns;

/// This app's own `workouts.csv` (`domain/export/csv_export.dart`), one
/// row per set. Every row names its weight and distance unit, and the
/// effort is read as reps in reserve, from `rpe` only where `rir` is
/// empty.
ForeignHistory readSoreToday(CsvTable table) {
  const format = ForeignFormat.soreToday;
  requireColumns(format, table, const [
    [_C.workoutId],
    [_C.startTime],
    [_C.exercise],
    [_C.setType],
    [_C.weight],
    [_C.reps],
  ]);
  final collector = WorkoutCollector();
  ForeignWeightUnit? fileUnit;
  for (final row in table.rows) {
    String cell(String name) => table.cell(row, name);
    final started = momentOf(cell(_C.startTime));
    final name = textOf(cell(_C.exercise));
    final unit = weightUnitOf(cell(_C.weightUnit));
    final set = _set(cell, unit ?? fileUnit ?? ForeignWeightUnit.kg);
    if (started == null || name == null || set == null || set.isEmpty) {
      collector.skippedRows++;
      continue;
    }
    fileUnit ??= unit;
    final id = textOf(cell(_C.workoutId)) ?? cell(_C.startTime);
    final workout = collector.workout(
      id,
      () => ForeignWorkout(
        key: 'soretoday|$id',
        startedAt: started,
        title: textOf(cell(_C.workoutName)),
        endedAt: momentOf(cell(_C.endTime)),
      ),
    );
    final exercise = workout.exercise(name)
      ..note ??= textOf(cell(_C.exerciseNotes));
    exercise.sets.add(set);
  }
  return ForeignHistory(
    format: format,
    workouts: collector.workouts,
    weightUnit: fileUnit ?? ForeignWeightUnit.kg,
    isUnitStated: true,
    skippedRows: collector.skippedRows,
  );
}

/// The kind of set a `set_type` cell names; `null` for one this app does
/// not know.
ForeignSetKind? _kindOf(String cell) =>
    switch (cell.toLowerCase().replaceAll(RegExp('[^a-z]'), '')) {
      'warmup' => ForeignSetKind.warmup,
      'working' || 'normal' || '' => ForeignSetKind.working,
      'drop' || 'dropset' => ForeignSetKind.drop,
      'partial' => ForeignSetKind.partial,
      'hold' => ForeignSetKind.hold,
      'myorep' => ForeignSetKind.myoRep,
      'extension' => ForeignSetKind.extension,
      _ => null,
    };

ForeignSet? _set(String Function(String) cell, ForeignWeightUnit unit) {
  final kind = _kindOf(cell(_C.setType));
  if (kind == null) return null;
  final rir = effortOf(cell(_C.rir), zeroIsRating: true);
  return ForeignSet(
    kind: kind,
    weightKg: kilogramsOf(cell(_C.weight), unit),
    weightText: textOf(cell(_C.weightText)),
    reps: countOf(cell(_C.reps)),
    seconds: countOf(cell(_C.seconds)),
    meters: _meters(cell(_C.distance), cell(_C.distanceUnit)),
    rir: rir,
    rpe: rir != null ? null : effortOf(cell(_C.rpe), zeroIsRating: false),
    restSeconds: countOf(cell(_C.restSeconds)),
    cardio: _cardio(cell),
  );
}

/// Metres to the centimetre; a distance without a unit is in kilometres.
double? _meters(String value, String unit) {
  final number = numberOf(value);
  if (number == null || number <= 0) return null;
  final per = switch (unit.trim().toLowerCase()) {
    'mi' || 'mile' || 'miles' => 1609.344,
    'm' || 'meter' || 'meters' || 'metres' => 1.0,
    _ => 1000.0,
  };
  return (number * per * 100).round() / 100;
}

CardioMetrics? _cardio(String Function(String) cell) {
  int? whole(String name) => numberOf(cell(name))?.round();
  final metrics = CardioMetrics(
    incline: numberOf(cell(_C.incline)),
    level: numberOf(cell(_C.level)),
    cadence: whole(_C.cadence),
    heartRate: whole(_C.heartRate),
    calories: whole(_C.calories),
    elevation: whole(_C.elevation),
    poolLength: whole(_C.poolLength),
    laps: whole(_C.laps),
    stroke: SwimStroke.ofName(cell(_C.stroke)),
    effort: whole(_C.effort),
  );
  return metrics.isEmpty ? null : metrics;
}
