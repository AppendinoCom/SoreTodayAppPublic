import 'csv_table.dart';
import 'fitbod_reader.dart';
import 'fitnotes_reader.dart';
import 'foreign_history.dart';
import 'hevy_reader.dart';
import 'sore_today_reader.dart';
import 'strong_reader.dart';

/// Reads [text] as an export of [format]. Weights in a file that does not
/// say its unit are read in [assumedUnit]. Throws a
/// [ForeignFileException] the lifter can act on when the file is not
/// that export.
ForeignHistory readForeignHistory(
  ForeignFormat format,
  String text, {
  ForeignWeightUnit assumedUnit = ForeignWeightUnit.kg,
}) {
  final table = CsvTable.parse(text);
  if (table.header.isEmpty || table.rows.isEmpty) {
    throw ForeignFileException(format, ForeignFileProblem.empty);
  }
  final history = switch (format) {
    ForeignFormat.hevy => readHevy(table),
    ForeignFormat.strong => readStrong(table, assumedUnit: assumedUnit),
    ForeignFormat.fitNotes => readFitNotes(table, assumedUnit: assumedUnit),
    ForeignFormat.fitbod => readFitbod(table),
    ForeignFormat.soreToday => readSoreToday(table),
  };
  if (history.workouts.isEmpty) {
    throw ForeignFileException(format, ForeignFileProblem.noSets);
  }
  return history;
}

/// The format whose columns [table] has, if any.
ForeignFormat? detectForeignFormat(CsvTable table) {
  if (table.has('workout_id') && table.has('set_type')) {
    return ForeignFormat.soreToday;
  }
  if (table.has('exercise_title') && table.has('start_time')) {
    return ForeignFormat.hevy;
  }
  if (table.has('Exercise Name') && table.has('Set Order')) {
    return ForeignFormat.strong;
  }
  if (table.has('isWarmup') && table.has('multiplier')) {
    return ForeignFormat.fitbod;
  }
  if (table.has('Exercise') && table.has('Category') && table.has('Date')) {
    return ForeignFormat.fitNotes;
  }
  return null;
}

/// Throws when [table] lacks one of [columns]; for each entry any of its
/// names will do, and the first one is the one the message gives.
void requireColumns(
  ForeignFormat format,
  CsvTable table,
  List<List<String>> columns,
) {
  for (final names in columns) {
    if (table.firstOf(names) != null) continue;
    final looksLike = detectForeignFormat(table);
    throw ForeignFileException(
      format,
      ForeignFileProblem.missingColumn,
      column: names.first,
      looksLike: looksLike == format ? null : looksLike,
    );
  }
}

/// Collects workouts by their key as rows come in, in file order.
class WorkoutCollector {
  final _byKey = <String, ForeignWorkout>{};
  var skippedRows = 0;

  /// The workout known by [key], made by [create] the first time.
  ForeignWorkout workout(String key, ForeignWorkout Function() create) =>
      _byKey.putIfAbsent(key, create);

  /// The workouts with at least one set, oldest first.
  List<ForeignWorkout> get workouts {
    final all = [
      for (final workout in _byKey.values)
        if (workout.setCount > 0) workout,
    ];
    return all..sort((a, b) => a.startedAt.compareTo(b.startedAt));
  }
}
