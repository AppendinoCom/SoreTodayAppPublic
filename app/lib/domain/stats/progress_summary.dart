import '../body_weight/weight_rate.dart';
import '../model/workout.dart';
import '../profile/training_profile.dart';
import 'muscle_progress.dart';
import 'strength_trend.dart';
import 'training_sets.dart';
import 'weekly_stats.dart';

/// The answer to "am I progressing?" for the lifter's goal. Every verdict
/// says only what the numbers carry: too little data is a verdict of its
/// own, never a guess.
enum ProgressVerdict {
  /// Nothing was trained yet.
  noData,

  /// Trained, but too little to tell for this goal.
  notEnoughData,

  /// Nothing trained in the last four weeks.
  nothingRecent,

  /// Most assessed muscles are going up (build muscle).
  muscleGrowing,

  /// Muscles neither clearly up nor down (build muscle).
  muscleHolding,

  /// More muscles going down than up (build muscle).
  muscleSlipping,

  /// The key lifts went up (get stronger).
  strengthUp,

  /// The key lifts held (get stronger).
  strengthHolding,

  /// The key lifts went down (get stronger).
  strengthDown,

  /// Weight goes down and the key lifts held (lose fat).
  losingKeepingStrength,

  /// Weight goes down, but the key lifts slipped (lose fat).
  losingStrengthSlipping,

  /// Weight goes down; no lifts to judge strength by (lose fat).
  losing,

  /// Weight holds (lose fat).
  weightHolding,

  /// Weight goes up (lose fat).
  weightGoingUp,

  /// More training days than the four weeks before (general fitness).
  trainingMore,

  /// About as many training days as before (general fitness).
  trainingSteady,

  /// Fewer training days than before (general fitness).
  trainingLess,
}

/// What a figure of the summary counts.
enum SummaryFigureKind {
  /// Workouts of the last four weeks.
  workouts,

  /// Work sets (warm-ups never count) of the last four weeks.
  hardSets,

  /// Records set in the last four weeks.
  records,

  /// The latest weigh-in, in kilograms.
  bodyWeight,

  /// Body weight change per week, in kilograms.
  weightPerWeek,
}

/// One number of the summary; [previous] is the same count over the four
/// weeks before, when comparing makes sense.
class SummaryFigure {
  const SummaryFigure(this.kind, this.value, {this.previous});

  final SummaryFigureKind kind;
  final double value;
  final double? previous;
}

/// The summary at the top of Progress.
class ProgressSummary {
  const ProgressSummary({
    required this.verdict,
    required this.figures,
    required this.weeks,
    this.change,
  });

  final ProgressVerdict verdict;

  /// The number behind the verdict, when one fits it: the median change of
  /// the key lifts as a share (0.04 is 4 %), or the kilograms a week.
  final double? change;

  /// Three figures, in the order shown.
  final List<SummaryFigure> figures;

  /// Training days per week, oldest first, for the small chart.
  final List<WeekValue> weeks;
}

/// Fewer assessed muscles than this cannot tell how the body grows.
const minAssessedMuscles = 3;

/// Fewer key lifts than this cannot tell how strength moves.
const minKeyLifts = 2;

/// A body weight rate within this many kilograms a week either way holds.
const weightHoldKilograms = 0.1;

/// Weeks the small chart covers.
const summaryWeeks = 8;

/// The summary for [goal] from [workouts] up to [now]. [muscles] and
/// [lifts] are the window's muscle progress and key lifts, [weightRate]
/// the body weight's rate (or `null`), [recordWorkoutIds] the workouts
/// that set a record with how many each set.
ProgressSummary progressSummary({
  required TrainingGoal? goal,
  required List<Workout> workouts,
  required DateTime now,
  List<MuscleProgress> muscles = const [],
  List<ExerciseTrend> lifts = const [],
  WeightRate? weightRate,
  Map<String, int> recordWorkoutIds = const {},
  int firstWeekday = DateTime.monday,
}) {
  final recent = _between(workouts, now, 0, 4);
  final verdict = workouts.isEmpty
      ? ProgressVerdict.noData
      : recent.isEmpty
      ? ProgressVerdict.nothingRecent
      : switch (goal) {
          TrainingGoal.buildMuscle => _muscleVerdict(muscles),
          TrainingGoal.getStronger => _strengthVerdict(lifts),
          TrainingGoal.loseFat => _fatVerdict(weightRate, lifts),
          TrainingGoal.generalFitness ||
          null => _trainingVerdict(workouts, now),
        };
  return ProgressSummary(
    verdict: verdict,
    change: _changeFor(verdict, lifts, weightRate),
    figures: goal == TrainingGoal.loseFat && weightRate != null
        ? _fatFigures(workouts, now, weightRate)
        : _trainingFigures(workouts, now, recordWorkoutIds),
    weeks: weeklyTrainingDays(
      workouts,
      now: now,
      weeks: summaryWeeks,
      firstWeekday: firstWeekday,
    ),
  );
}

/// Workouts started between [fromWeeksAgo] and [toWeeksAgo] weeks before
/// [now] (the nearer bound included).
List<Workout> _between(
  List<Workout> workouts,
  DateTime now,
  int fromWeeksAgo,
  int toWeeksAgo,
) {
  final end = now.subtract(Duration(days: 7 * fromWeeksAgo));
  final start = now.subtract(Duration(days: 7 * toWeeksAgo));
  return [
    for (final w in workouts)
      if (w.startedAt.isAfter(start) && !w.startedAt.isAfter(end)) w,
  ];
}

ProgressVerdict _muscleVerdict(List<MuscleProgress> muscles) {
  final assessed = [
    for (final m in muscles)
      if (m.status != MuscleStatus.notEnoughData) m.status,
  ];
  if (assessed.length < minAssessedMuscles) {
    return ProgressVerdict.notEnoughData;
  }
  final up = assessed.where((s) => s == MuscleStatus.progressing).length;
  final down = assessed.where((s) => s == MuscleStatus.declining).length;
  if (down > up) return ProgressVerdict.muscleSlipping;
  if (up > down && up * 2 >= assessed.length) {
    return ProgressVerdict.muscleGrowing;
  }
  return ProgressVerdict.muscleHolding;
}

ProgressVerdict _strengthVerdict(List<ExerciseTrend> lifts) {
  if (lifts.length < minKeyLifts) return ProgressVerdict.notEnoughData;
  final median = medianOf([for (final l in lifts) l.change]);
  if (median >= strengthGainShare) return ProgressVerdict.strengthUp;
  if (median <= -strengthLossShare) return ProgressVerdict.strengthDown;
  return ProgressVerdict.strengthHolding;
}

ProgressVerdict _fatVerdict(WeightRate? rate, List<ExerciseTrend> lifts) {
  if (rate == null) return ProgressVerdict.notEnoughData;
  final perWeek = rate.kilogramsPerWeek;
  if (perWeek > weightHoldKilograms) return ProgressVerdict.weightGoingUp;
  if (perWeek > -weightHoldKilograms) return ProgressVerdict.weightHolding;
  if (lifts.length < minKeyLifts) return ProgressVerdict.losing;
  return strengthKept(lifts)!
      ? ProgressVerdict.losingKeepingStrength
      : ProgressVerdict.losingStrengthSlipping;
}

ProgressVerdict _trainingVerdict(List<Workout> workouts, DateTime now) {
  final recent = trainingDays(_between(workouts, now, 0, 4)).length;
  final before = trainingDays(_between(workouts, now, 4, 8)).length;
  if (before == 0) return ProgressVerdict.notEnoughData;
  if (recent > before) return ProgressVerdict.trainingMore;
  if (recent < before) return ProgressVerdict.trainingLess;
  return ProgressVerdict.trainingSteady;
}

double? _changeFor(
  ProgressVerdict verdict,
  List<ExerciseTrend> lifts,
  WeightRate? rate,
) => switch (verdict) {
  ProgressVerdict.strengthUp ||
  ProgressVerdict.strengthHolding ||
  ProgressVerdict.strengthDown => medianOf([for (final l in lifts) l.change]),
  ProgressVerdict.losingKeepingStrength ||
  ProgressVerdict.losingStrengthSlipping ||
  ProgressVerdict.losing ||
  ProgressVerdict.weightHolding ||
  ProgressVerdict.weightGoingUp => rate?.kilogramsPerWeek,
  _ => null,
};

List<SummaryFigure> _trainingFigures(
  List<Workout> workouts,
  DateTime now,
  Map<String, int> records,
) {
  final recent = _between(workouts, now, 0, 4);
  final before = _between(workouts, now, 4, 8);
  int sets(List<Workout> ws) => ws.fold(
    0,
    (sum, w) => sum + workSetCount(w.exercises.expand((e) => e.sets)),
  );
  final recentRecords = recent.fold(0, (sum, w) => sum + (records[w.id] ?? 0));
  return [
    SummaryFigure(
      SummaryFigureKind.workouts,
      recent.length.toDouble(),
      previous: before.length.toDouble(),
    ),
    SummaryFigure(
      SummaryFigureKind.hardSets,
      sets(recent).toDouble(),
      previous: sets(before).toDouble(),
    ),
    SummaryFigure(SummaryFigureKind.records, recentRecords.toDouble()),
  ];
}

List<SummaryFigure> _fatFigures(
  List<Workout> workouts,
  DateTime now,
  WeightRate rate,
) => [
  SummaryFigure(SummaryFigureKind.bodyWeight, rate.latest.kilograms),
  SummaryFigure(SummaryFigureKind.weightPerWeek, rate.kilogramsPerWeek),
  SummaryFigure(
    SummaryFigureKind.workouts,
    _between(workouts, now, 0, 4).length.toDouble(),
    previous: _between(workouts, now, 4, 8).length.toDouble(),
  ),
];
