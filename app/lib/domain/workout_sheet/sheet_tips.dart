import '../gym/gym.dart';
import '../gym/gym_loads.dart';
import '../library/movement.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/slot.dart';
import '../plates/bar_kind.dart';
import '../progression/percent_load.dart';
import '../progression/progression_rule.dart';
import '../settings/app_prefs.dart';
import '../tips/weight_tips.dart';
import '../wellness/workout_readiness.dart';
import '../workout_sheet.dart';
import 'effort.dart';

/// The set of [sheet] to do next: the first open one after the last set
/// logged. `null` when nothing is left, and for an exercise passed on or
/// completed early.
///
/// Warm-ups left open behind a logged set are over; they are not "next".
SetLine? nextLine(ExerciseSheet sheet) {
  if (sheet.isClosed) return null;
  final lines = sheet.lines;
  final lastLogged = lines.lastIndexWhere((line) => line.isLogged);
  for (final line in lines.skip(lastLogged + 1)) {
    if (!line.isLogged) return line;
  }
  for (final line in lines) {
    if (!line.isLogged && !line.isWarmup) return line;
  }
  return null;
}

/// Whether [line] is the set of [sheet] to do next.
bool isNextLine(ExerciseSheet sheet, SetLine line) {
  final next = nextLine(sheet);
  return next != null && next.type == line.type && next.index == line.index;
}

/// What the plates of the exercise of [sheet] go on. `null` when the
/// plates calculator has nothing to say: it is switched off, the exercise
/// is not logged as a weight, or it is not loaded with plates.
BarKind? barOf(ExerciseSheet sheet, Exercise? exercise, AppPrefs prefs) {
  if (!prefs.showPlatesCalculator || exercise == null) return null;
  if (sheet.inputMode != SetInputMode.numeric) return null;
  return detectBarKind(exercise.storedName, equipment: exercise.equipment);
}

/// The weights [gym] has for the exercise of [sheet]; `null` without a
/// gym, for an exercise not logged as a weight, or one the gym does not
/// limit.
WeightSteps? stepsOf(
  ExerciseSheet sheet,
  Exercise? exercise,
  Gym? gym,
  AppPrefs prefs,
) {
  if (gym == null || exercise == null) return null;
  if (sheet.inputMode != SetInputMode.numeric) return null;
  return weightStepsFor(exercise, gym, settings: prefs.plates);
}

/// The weights the tips of [sheet] are rounded to (`tipGrid`): the
/// watch's weight wheel steps through the same ones.
WeightGrid sheetGrid(
  ExerciseSheet sheet,
  Exercise? exercise,
  Gym? gym,
  AppPrefs prefs,
) => tipGrid(
  prefs,
  bar: barOf(sheet, exercise, prefs),
  steps: stepsOf(sheet, exercise, gym, prefs),
);

/// [sheetGrid] of an exercise looked at outside a workout: what its plan
/// asks for there is what the workout will ask for.
WeightGrid plannedGrid(Exercise? exercise, Gym? gym, AppPrefs prefs) => tipGrid(
  prefs,
  bar: exercise == null || !prefs.showPlatesCalculator
      ? null
      : detectBarKind(exercise.storedName, equipment: exercise.equipment),
  steps: exercise == null || gym == null
      ? null
      : weightStepsFor(exercise, gym, settings: prefs.plates),
);

/// Whose one-rep max the percentages of [sheet] count from; `null` when
/// its plan has none. An exercise standing in for the slot's own in this
/// workout goes by its own maximum.
String? percentMaxIdOf(ExerciseSheet sheet) {
  final slot = sheet.slot;
  if (slot == null || !slot.usesPercent) return null;
  return sheet.isSwapped ? sheet.exerciseId : slot.maxExerciseId;
}

/// What the percentages of [sheet] come to in kilograms; `null` where the
/// plan has none or the maximum is not known (see [percentLoadOf]).
PercentLoad? sheetPercentLoad(
  ExerciseSheet sheet, {
  required Exercise? exercise,
  required AppPrefs prefs,
  required Gym? gym,
  required TrainingHistory history,
  required DateTime now,
}) {
  final maxId = percentMaxIdOf(sheet);
  if (maxId == null) return null;
  return percentLoadOf(
    exercise,
    history: history.of(maxId),
    grid: sheetGrid(sheet, exercise, gym, prefs),
    now: now,
  );
}

/// The weight tips of [sheet] in a workout that is being done: from its
/// plan, what is logged of it so far, the lifter's [history] and the
/// program [week] it is trained in (see `weekEffortOf`).
///
/// None for an exercise outside the plan (nothing says what its sets aim
/// for) and for one passed on. [routineRule] is the progression rule of
/// the workout's routine (or program day). In a [gym], the weights are
/// rounded to what it has for the exercise (`weightStepsFor`). [ease]
/// comes from the workout's Readiness mark (`easeOf`), so every screen
/// that shows a tip, the watch's too, holds the same weights.
SlotTips sheetTips(
  ExerciseSheet sheet, {
  required Exercise? exercise,
  required AppPrefs prefs,
  Gym? gym,
  required TrainingHistory history,
  required DateTime now,
  WeekEffort week = WeekEffort.none,
  ProgressionRule? routineRule,
  ReadinessEase ease = ReadinessEase.none,
}) {
  final slot = sheet.slot;
  if (slot == null || sheet.isClosed) return SlotTips.none;
  return suggestSlot(
    slot: slot,
    prefs: prefs,
    now: now,
    logged: [
      for (final line in sheet.lines)
        if (line.logged != null) line.logged!,
    ],
    history: history.of(sheet.exerciseId, slotId: sheet.slotId),
    lastTrainedAt: history.lastTrainedAt,
    bar: barOf(sheet, exercise, prefs),
    steps: stepsOf(sheet, exercise, gym, prefs),
    week: week,
    routineRule: routineRule,
    isBodyweight: isBodyweightExercise(exercise),
    ease: ease,
    max: sheetPercentLoad(
      sheet,
      exercise: exercise,
      prefs: prefs,
      gym: gym,
      history: history,
      now: now,
    )?.max,
  );
}

/// The tip of [line] among [tips]. A set on top of the plan has none: the
/// tips follow the planned sets.
///
/// A warm-up whose plan names its reps keeps them over the generic reps
/// of a share of the working weight: the plan often has none, and such a
/// tip must not say "6-10" beside a row that says "8-10". A warm-up tip
/// from the lifter's own earlier warm-up (it carries the reps done then,
/// `baseReps`) keeps those reps: the lifter's ramp of 52 kg × 4 is what
/// they do, whatever range the plan writes.
SetTip? tipOfLine(SlotTips tips, SetLine line) {
  if (line.isExtra) return null;
  final tip = tips.of(line.type, line.index);
  final reps = line.planned?.reps;
  if (tip == null || !line.isWarmup || reps == null) return tip;
  if (tip.baseReps != null) return tip;
  return SetTip(
    type: tip.type,
    index: tip.index,
    reason: tip.reason,
    weight: tip.weight,
    repsMin: reps.min,
    repsMax: reps.max,
    rir: tip.rir,
    baseWeight: tip.baseWeight,
    baseReps: tip.baseReps,
    repsOff: tip.repsOff,
    factor: tip.factor,
    seconds: tip.seconds,
    orMore: tip.orMore,
    rule: tip.rule,
    percent: tip.percent,
    oneRepMax: tip.oneRepMax,
  );
}

/// The reps in reserve a tip may name on [line], if any.
///
/// Never on a warm-up and never on an exercise that does not track RIR
/// (see `asksForRir`), whatever the tip carries. Nor where the plan of the
/// set names its RIR itself: the row shows that already.
num? tipRir(ExerciseSheet sheet, SetLine line, SetTip tip) {
  if (!asksForRir(sheet, line)) return null;
  return line.planned?.rir == null ? tip.rir : null;
}

/// Which way a tip moves the weight against what it starts from.
enum TipTrend { up, down, steady }

/// The direction of [tip]: heavier or lighter than its base weight, or the
/// same (also when it has no base to compare with, as a warm-up).
TipTrend tipTrend(SetTip tip) {
  if (tip.type != SetType.working) return TipTrend.steady;
  final rule = tip.rule;
  if (rule != null && tip.reason == TipReason.rule) {
    if (rule.outcome.isIncrease) return TipTrend.up;
    return rule.outcome.isReset ? TipTrend.down : TipTrend.steady;
  }
  final change = tip.change ?? 0;
  if (change.abs() < 0.01) return TipTrend.steady;
  return change > 0 ? TipTrend.up : TipTrend.down;
}
