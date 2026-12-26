import 'package:collection/collection.dart';

import '../../domain/model/exercise.dart';
import '../../domain/model/program.dart';
import '../../domain/model/routine.dart';
import '../../domain/model/slot.dart';
import '../../domain/model/workout.dart';
import '../../domain/wellness/eased_cardio.dart';
import '../../domain/wellness/readiness_cardio_apply.dart';
import '../../domain/workout_sheet.dart';
import '../../domain/watch/watch_start.dart';
import '../../domain/workout_sheet/sheet_progress.dart';

export '../../domain/workout_sheet/set_entry.dart';

/// A workout laid out for the screen.
class WorkoutView {
  const WorkoutView({
    required this.workout,
    required this.sheets,
    required this.exercises,
    required this.notes,
    this.program,
    this.day,
    this.plannedDay,
    this.tracksEffort = true,
    this.runDay,
    this.baseDay,
    this.openKey,
    this.focusKey,
    this.starts = const {},
    this.isEditing = false,
  });

  final Workout workout;

  /// The program and the plan of the day the workout belongs to, if any.
  final Program? program;
  final Routine? day;

  /// [day] as planned, effort targets included where the lifter does not
  /// track effort: what an edit of the plan starts from, so that hiding
  /// effort never throws a target away.
  final Routine? plannedDay;

  /// Whether this workout tracks effort (RIR or RPE). Where it does not,
  /// [day] has no effort targets and effort already logged is not shown.
  final bool tracksEffort;

  /// The day as the run plans it, the lifter's lasting changes included and
  /// those for this workout alone left out; `null` in a free workout.
  final Routine? runDay;

  /// The day as the program itself prescribes it, without the lifter's own
  /// changes: what "the original exercise" of a slot means.
  final Routine? baseDay;
  final List<ExerciseSheet> sheets;
  final Map<String, Exercise> exercises;

  /// The lifter's own notes per exercise, newest first.
  final Map<String, List<ExerciseNote>> notes;

  /// The exercise whose card is open; `null` when all are closed.
  final String? openKey;

  /// The exercise being worked on, which the watch shows: the open card
  /// while it has sets left, else the one in focus before
  /// (`focusSheetKey`). `null` once nothing is left, and in a finished
  /// workout.
  final String? focusKey;

  /// What the rows of an exercise start from, per `ExerciseSheet.key`,
  /// where the lifter picked it on the watch; the phone's own rows start
  /// from their reference elsewhere (`setStartOf`).
  final Map<String, StartSource> starts;

  bool get isFinished => workout.completedAt != null;

  /// A finished workout opened to correct it (from History): its sets can
  /// be changed, added and removed, and it stays finished.
  final bool isEditing;

  /// Nothing can be changed: a finished workout that is not being edited.
  bool get isReadOnly => isFinished && !isEditing;

  /// A workout outside a program: its plan is its own to change.
  bool get isFree => workout.isFree;

  /// The name the workout goes by, if it has one: the day of its program,
  /// or what a free workout was started as.
  String? get name {
    final own = isFree ? workout.name?.trim() : day?.name;
    return own == null || own.isEmpty ? null : own;
  }

  /// What easing for Readiness changed in the workout's cardio
  /// (`cardioEaseChangeOf`); `null` when it changed none.
  CardioEaseChange? get cardioEase => cardioEaseChangeOf(workout.readiness, [
    for (final sheet in sheets) ?sheet.slot,
  ]);

  /// The week to show with the workout; `null` outside a program and in a
  /// program that is a plain set of routines, which has no weeks to name.
  int? get weekNumber => program != null && program!.weeks.isEmpty
      ? null
      : workout.position?.weekNumber;

  WorkoutProgress get progress => WorkoutProgress.of(sheets);

  ExerciseSheet? sheetOf(String key) =>
      sheets.firstWhereOrNull((sheet) => sheet.key == key);

  /// The slot of [sheet] as the program itself has it.
  Slot? baseSlotOf(ExerciseSheet sheet) =>
      baseDay?.slots.firstWhereOrNull((slot) => slot.id == sheet.slot?.id);

  /// The exercise the program itself puts in the slot of [sheet].
  String? originalExerciseIdOf(ExerciseSheet sheet) =>
      baseSlotOf(sheet)?.exerciseId;

  /// Something else than the program's own exercise is done in the slot.
  bool isAlternative(ExerciseSheet sheet) {
    final original = originalExerciseIdOf(sheet);
    return original != null && sheet.exerciseId != original;
  }

  /// The exercises the plan offers instead of the slot's own, best first,
  /// without the one being done.
  List<Exercise> alternativesOf(ExerciseSheet sheet) {
    final base = baseSlotOf(sheet) ?? sheet.slot;
    if (base == null) return const [];
    final ids =
        base.substitutionIds ??
        exercises[base.exerciseId]?.substitutionIds ??
        const <String>[];
    return [
      for (final id in ids)
        if (id != sheet.exerciseId && exercises[id] != null) exercises[id]!,
    ];
  }

  /// What the plan has for the slot of [sheet] besides the exercise being
  /// done: the program's own where another stands in, then its
  /// alternatives. Deleted exercises are not offered, apart from the
  /// program's own, which is the way back to the plan.
  List<Exercise> plannedChoicesOf(ExerciseSheet sheet) {
    final originalId = originalExerciseIdOf(sheet);
    final original = exercises[originalId];
    return [
      if (original != null && original.id != sheet.exerciseId) original,
      ...alternativesOf(sheet)
          .where((e) => e.id != originalId && !e.isArchived),
    ];
  }

  /// The named technique of the slot's set extensions, if it has one.
  Technique? techniqueOf(ExerciseSheet sheet) => program?.techniques
      .firstWhereOrNull((t) => t.id == sheet.slot?.techniqueId);

  /// The plan's cue for the exercise of [sheet]. A swapped-in exercise
  /// shows its own, not the one written for the exercise it replaces.
  String coachingNoteOf(ExerciseSheet sheet) {
    final own = exercises[sheet.exerciseId]?.note;
    final note = sheet.isSwapped ? own : sheet.slot?.note ?? own;
    return note?.trim() ?? '';
  }
}

class WorkoutNotFound implements Exception {
  const WorkoutNotFound();
}

/// Whether the workout can be thrown away: any workout still going, of a
/// program day or free (a cardio session too). A finished workout already
/// counts in history and stays.
bool canDiscardWorkout(WorkoutView view) => !view.isFinished;
