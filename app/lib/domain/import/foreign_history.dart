/// A training history as another app exports it, read but not yet taken
/// into this app's model.
library;

import '../cardio/cardio_metrics.dart';

/// The apps whose exports can be read.
enum ForeignFormat {
  hevy('Hevy'),
  strong('Strong'),
  fitNotes('FitNotes'),
  fitbod('Fitbod'),

  /// This app's own CSV export (`workouts.csv`).
  soreToday('Sore Today CSV');

  const ForeignFormat(this.label);

  /// The app's name, which is the same in every language.
  final String label;
}

/// What kind of set a row of the file is. The other apps know only the
/// first three; this app's own export has every kind it logs.
enum ForeignSetKind { warmup, working, drop, partial, hold, myoRep, extension }

/// The unit the file's weights are in.
enum ForeignWeightUnit { kg, lb }

/// One set as the file has it, in this app's units.
class ForeignSet {
  const ForeignSet({
    this.kind = ForeignSetKind.working,
    this.weightKg,
    this.reps,
    this.seconds,
    this.meters,
    this.rpe,
    this.rir,
    this.toFailure = false,
    this.note,
    this.weightText,
    this.restSeconds,
    this.cardio,
  });

  final ForeignSetKind kind;
  final double? weightKg;
  final int? reps;
  final int? seconds;

  /// Distance; this app keeps none yet, so it is counted, not stored.
  final double? meters;

  /// Effort as the file wrote it; `null` when not rated.
  final double? rpe;

  /// Reps in reserve, which only this app's own export writes; it wins
  /// over [rpe].
  final double? rir;

  /// The file marks the set as taken to failure.
  final bool toFailure;
  final String? note;

  /// What was used instead of a weight, e.g. a band colour.
  final String? weightText;

  /// Rest taken after the set.
  final int? restSeconds;

  /// Incline, heart rate and the like of a cardio set.
  final CardioMetrics? cardio;

  /// Whether the row measured anything at all.
  bool get isEmpty =>
      (weightKg ?? 0) == 0 &&
      (reps ?? 0) == 0 &&
      (seconds ?? 0) == 0 &&
      (meters ?? 0) == 0 &&
      weightText == null &&
      cardio == null;
}

/// The sets of one exercise in a workout, under the name the file gives it.
class ForeignExercise {
  ForeignExercise({required this.name, this.category});

  final String name;

  /// What the file says the exercise trains, e.g. FitNotes' `Chest`.
  final String? category;
  final List<ForeignSet> sets = [];

  /// The note the file has on the exercise in this workout.
  String? note;
}

/// One workout of the file.
class ForeignWorkout {
  ForeignWorkout({
    required this.key,
    required this.startedAt,
    this.title,
    this.endedAt,
    this.note,
  });

  /// What tells the workout apart in the file, the same in every export
  /// of it: the stable id of the imported workout is made from it.
  final String key;
  final DateTime startedAt;
  final String? title;
  DateTime? endedAt;
  String? note;
  final List<ForeignExercise> exercises = [];

  int get setCount =>
      exercises.fold(0, (count, exercise) => count + exercise.sets.length);

  /// The exercise called [name] in this workout, added when it is new.
  ForeignExercise exercise(String name, {String? category}) {
    for (final exercise in exercises) {
      if (exercise.name == name) return exercise;
    }
    final added = ForeignExercise(name: name, category: category);
    exercises.add(added);
    return added;
  }
}

/// Everything read from one file.
class ForeignHistory {
  const ForeignHistory({
    required this.format,
    required this.workouts,
    required this.weightUnit,
    required this.isUnitStated,
    this.skippedRows = 0,
    this.walks = const [],
  });

  final ForeignFormat format;

  /// Oldest first.
  final List<ForeignWorkout> workouts;

  /// The unit the weights were read in.
  final ForeignWeightUnit weightUnit;

  /// Whether the file says its unit; when not, [weightUnit] is an
  /// assumption the lifter may correct.
  final bool isUnitStated;

  /// Rows with no date, no exercise or nothing measured.
  final int skippedRows;

  /// Workouts that are nothing but a walk, where the app keeps every walk
  /// of the phone as a workout of its own. Known also when they were left
  /// out of [workouts].
  final List<ForeignWorkout> walks;

  /// The same history with its [walks] left out.
  ForeignHistory withoutWalks() {
    if (walks.isEmpty) return this;
    final walked = walks.toSet();
    return ForeignHistory(
      format: format,
      workouts: [
        for (final workout in workouts)
          if (!walked.contains(workout)) workout,
      ],
      weightUnit: weightUnit,
      isUnitStated: isUnitStated,
      skippedRows: skippedRows,
      walks: walks,
    );
  }
}

/// Why a file cannot be read as the export the lifter said it is.
enum ForeignFileProblem {
  /// Nothing in it, or only a header.
  empty,

  /// A column the format always has is not there.
  missingColumn,

  /// The columns are right, but not one row is a set.
  noSets,
}

class ForeignFileException implements Exception {
  const ForeignFileException(
    this.format,
    this.problem, {
    this.column,
    this.looksLike,
  });

  /// The format the file was read as.
  final ForeignFormat format;
  final ForeignFileProblem problem;

  /// The missing column, as the format names it.
  final String? column;

  /// Another format whose columns the file has.
  final ForeignFormat? looksLike;

  @override
  String toString() =>
      'ForeignFileException(${format.name}, ${problem.name}, $column)';
}
