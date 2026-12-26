import '../gym/gym.dart';
import '../model/exercise.dart';
import '../model/workout.dart';
import '../progression/percent_load.dart';
import '../settings/app_prefs.dart';
import '../tips/tip_history.dart';
import '../workout_sheet.dart';
import 'set_entry.dart';
import 'sheet_tips.dart';

/// [sheets] with the empty fields of every set planned as a percentage of
/// a one-rep max showing what the plan asks for (`SetLine.reference`): the
/// weight the percentage comes to, the lower end of a range, instead of
/// the weight of last time. An untyped tick then logs the plan.
///
/// The reps are the plan's; within a range, last time's count held in it
/// ([startReps]). A set without a count of its own (`AMRAP`) keeps last
/// time's. Without a known maximum nothing changes.
List<ExerciseSheet> withPercentReferences(
  List<ExerciseSheet> sheets, {
  required Map<String, Exercise> exercises,
  required AppPrefs prefs,
  required Gym? gym,
  required TrainingHistory history,
  required DateTime now,
}) => [
  for (final sheet in sheets)
    switch (sheetPercentLoad(
      sheet,
      exercise: exercises[sheet.exerciseId],
      prefs: prefs,
      gym: gym,
      history: history,
      now: now,
    )) {
      final load? => sheet.withLines([
        for (final line in sheet.lines) _withLoad(line, load, now),
      ]),
      null => sheet,
    },
];

SetLine _withLoad(SetLine line, PercentLoad load, DateTime now) {
  final percent = line.planned?.percent;
  if (percent == null) return line;
  final reps = line.planned?.reps;
  return line.withPlannedLoad(
    LoggedSet(
      type: line.type,
      index: line.index,
      loggedAt: now,
      weight: load.of(percent).from,
      reps: startReps(reps?.min, reps?.max, line.reference?.reps),
      seconds: line.reference?.seconds,
    ),
  );
}
