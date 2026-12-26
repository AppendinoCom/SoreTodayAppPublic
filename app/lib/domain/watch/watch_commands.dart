import '../cardio/cardio_clock_sync.dart';
import '../model/planned_set.dart';
import '../workout_sheet.dart';
import 'watch_event.dart';

/// What the phone does with an event of the watch, decided from the
/// workout as it stands ([commandOf]); the data layer carries it out
/// through the same calls the workout screen makes.
sealed class WatchCommand {
  const WatchCommand();
}

/// Log [line] of [sheet] with [values], or overwrite what it holds.
final class LogSetCommand extends WatchCommand {
  const LogSetCommand({
    required this.sheet,
    required this.line,
    required this.values,
  });

  final ExerciseSheet sheet;
  final SetLine line;
  final WatchSetValues values;
}

/// Pass on [sheet] in this workout.
final class SkipExerciseCommand extends WatchCommand {
  const SkipExerciseCommand(this.sheet);

  final ExerciseSheet sheet;
}

/// Open the card of [sheet] on the workout screen: the exercise in focus.
final class OpenExerciseCommand extends WatchCommand {
  const OpenExerciseCommand(this.sheet);

  final ExerciseSheet sheet;
}

/// The rows of [sheet] start from [source] (`setStartOf`).
final class ChooseStartCommand extends WatchCommand {
  const ChooseStartCommand(this.sheet, this.source);

  final ExerciseSheet sheet;
  final StartSource source;
}

/// Complete [sheet] early at [at], with what was logged of it.
final class CompleteExerciseCommand extends WatchCommand {
  const CompleteExerciseCommand(this.sheet, this.at);

  final ExerciseSheet sheet;
  final DateTime at;
}

/// One more set of [type] for [sheet].
final class AddSetCommand extends WatchCommand {
  const AddSetCommand(this.sheet, this.type);

  final ExerciseSheet sheet;
  final SetType type;
}

/// Do [exerciseId] in the slot of [sheet], in this workout only.
final class SwapExerciseCommand extends WatchCommand {
  const SwapExerciseCommand(this.sheet, this.exerciseId);

  final ExerciseSheet sheet;
  final String exerciseId;
}

/// Do [action] at [at] to the session clock of [sheet].
final class CardioClockCommand extends WatchCommand {
  const CardioClockCommand(this.sheet, this.action, this.at, {this.segment});

  final ExerciseSheet sheet;
  final CardioAction action;
  final DateTime at;
  final int? segment;
}

/// The lifter changed the rest on the watch at [at]: it ends at [endsAt],
/// or now when `null` (Skip). The phone's rest timer decides what that
/// means for the rest it runs (`watchRestChangeOf`).
final class ChangeRestCommand extends WatchCommand {
  const ChangeRestCommand({required this.at, this.endsAt});

  final DateTime at;
  final DateTime? endsAt;
}

/// Finish the workout at [at]. With [healthSaved] the watch saved it to
/// Health, so the phone does not.
final class FinishWorkoutCommand extends WatchCommand {
  const FinishWorkoutCommand({required this.at, required this.healthSaved});

  final DateTime at;
  final bool healthSaved;
}

/// Throw the open workout away, as Discard on the phone does.
final class DiscardWorkoutCommand extends WatchCommand {
  const DiscardWorkoutCommand();
}

/// The watch owns the Health workout of this workout from now on.
final class ClaimHealthCommand extends WatchCommand {
  const ClaimHealthCommand(this.workoutId);

  final String workoutId;
}

/// Start what the watch's Today card offers.
final class StartTodayCommand extends WatchCommand {
  const StartTodayCommand();
}

/// The command for [event] in the workout [workoutId] laid out as
/// [sheets], finished at [finishedAt] (`null` while in progress).
///
/// `null` when there is nothing to do: the event is about another
/// workout, an exercise or set the workout no longer has, a skipped set
/// (nothing is logged for it), a log without values, a set changed on
/// the phone after the watch logged it (the later change wins, as in
/// the sync), or a finish of a workout that is finished already.
///
/// [aliases] are ids the watch made on its own that were merged into
/// [workoutId] (W15): their events count as this workout's.
WatchCommand? commandOf(
  WatchEvent event, {
  required String? workoutId,
  required List<ExerciseSheet> sheets,
  DateTime? finishedAt,
  Set<String> aliases = const {},
}) {
  bool other(String id) => id != workoutId && !aliases.contains(id);
  switch (event) {
    case WorkoutStarted():
      // Made by the link before any other event of it (watchStartOf).
      return null;
    case StartRequested():
      return workoutId == null ? const StartTodayCommand() : null;
    case SessionStarted(:final workoutId):
      return ClaimHealthCommand(workoutId);
    case SetSkipped():
      return null;
    case SetLogged(:final set, :final values) ||
        SetEdited(:final set, :final values):
      if (other(_workoutOf(event)!) || values.isEmpty) return null;
      return _logCommand(event, set, values, sheets);
    case ExerciseSkipped(:final exerciseKey):
      if (other(event.workoutId)) return null;
      final sheet = _sheet(sheets, exerciseKey);
      return sheet == null || sheet.isSkipped
          ? null
          : SkipExerciseCommand(sheet);
    case ExerciseOpened(:final exerciseKey):
      if (other(event.workoutId) || finishedAt != null) return null;
      final sheet = _sheet(sheets, exerciseKey);
      return sheet == null ? null : OpenExerciseCommand(sheet);
    case StartChosen(:final exerciseKey, :final source):
      if (other(event.workoutId) || finishedAt != null) return null;
      final sheet = _sheet(sheets, exerciseKey);
      return sheet == null ? null : ChooseStartCommand(sheet, source);
    case ExerciseCompleted(:final exerciseKey):
      if (other(event.workoutId)) return null;
      final sheet = _sheet(sheets, exerciseKey);
      // Nothing to do for an exercise settled already (done, skipped or
      // completed on the phone meanwhile).
      return sheet == null || sheet.isSettled
          ? null
          : CompleteExerciseCommand(sheet, event.at);
    case SetAdded(:final exerciseKey, :final type):
      if (other(event.workoutId)) return null;
      final sheet = _sheet(sheets, exerciseKey);
      return sheet == null ? null : AddSetCommand(sheet, type);
    case ExerciseSwapped(:final exerciseKey, :final exerciseId):
      if (other(event.workoutId)) return null;
      final sheet = _sheet(sheets, exerciseKey);
      // Only a slot of the plan can be swapped; the same exercise is a no-op.
      if (sheet?.slot == null || sheet!.exerciseId == exerciseId) return null;
      return SwapExerciseCommand(sheet, exerciseId);
    case CardioControl(:final exerciseKey, :final action, :final segment):
      if (other(event.workoutId) || finishedAt != null) return null;
      final sheet = _sheet(sheets, exerciseKey);
      return sheet == null
          ? null
          : CardioClockCommand(sheet, action, event.at, segment: segment);
    case RestChanged(:final endsAt):
      if (other(event.workoutId) || finishedAt != null) return null;
      return ChangeRestCommand(at: event.at, endsAt: endsAt);
    case WorkoutDiscarded():
      // A finished workout is never thrown away by a late Discard.
      if (other(event.workoutId) || finishedAt != null) return null;
      return const DiscardWorkoutCommand();
    case WorkoutFinished(:final healthSaved):
      if (other(event.workoutId) || finishedAt != null) return null;
      return FinishWorkoutCommand(at: event.at, healthSaved: healthSaved);
  }
}

/// What the phone does when the watch says it started a workout alone:
/// nothing when it has it already ([known]), make it when no other is
/// open, else ask the lifter once (keep both, or merge into the open one).
enum WatchStart { none, create, ask }

WatchStart watchStartOf({
  required bool known,
  required String? openWorkoutId,
}) => known
    ? WatchStart.none
    : openWorkoutId == null
    ? WatchStart.create
    : WatchStart.ask;

String? _workoutOf(WatchEvent event) => switch (event) {
  SetLogged(:final workoutId) || SetEdited(:final workoutId) => workoutId,
  _ => null,
};

WatchCommand? _logCommand(
  WatchEvent event,
  WatchSetRef set,
  WatchSetValues values,
  List<ExerciseSheet> sheets,
) {
  final sheet = _sheet(sheets, set.exerciseKey);
  if (sheet == null) return null;
  final line = sheet.lines
      .where((l) => l.type == set.type && l.index == set.index)
      .firstOrNull;
  if (line == null) return null;
  final logged = line.logged;
  if (logged != null &&
      (logged.modifiedAt ?? logged.loggedAt).isAfter(event.at)) {
    return null;
  }
  return LogSetCommand(sheet: sheet, line: line, values: values);
}

ExerciseSheet? _sheet(List<ExerciseSheet> sheets, String key) =>
    sheets.where((sheet) => sheet.key == key).firstOrNull;
