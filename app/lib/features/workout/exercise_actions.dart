import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../domain/model/slot.dart';
import '../../domain/plan/edit/day_edit.dart';
import '../../domain/workout_sheet.dart';
import '../../domain/workout_sheet/exercise_completion.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/exercise_video.dart';
import '../exercises/exercise_form_sheet.dart';
import 'sheets/alternatives_sheet.dart';
import 'sheets/edit_sets_flow.dart';
import 'sheets/exercise_history_sheet.dart';
import 'sheets/logging_sheet.dart';
import 'sheets/notes_sheet.dart';
import 'sheets/taken_sheet.dart';
import 'sheets/technique_sheet.dart';
import 'workout_changes.dart';
import 'workout_controller.dart';
import 'workout_exercise_removal.dart';
import 'workout_plan_actions.dart';
import 'workout_taken_actions.dart';
import 'workout_widgets.dart';

/// What a lifter can do to an exercise of a workout, from the card's menu
/// or by swiping the card.
enum ExerciseAction {
  technique,
  swap,
  taken,
  editSets,
  editExercise,
  complete,
  reopen,
  skip,
  notes,
  note,
  history,
  rest,
  logging,
  video,
  reorder,
  reset,
  remove,
}

extension ExerciseActionLook on ExerciseAction {
  IconData get icon => switch (this) {
    ExerciseAction.technique => Icons.bolt_rounded,
    ExerciseAction.notes => Icons.sticky_note_2_outlined,
    ExerciseAction.rest => Icons.timer_outlined,
    ExerciseAction.swap => Icons.swap_horiz_rounded,
    ExerciseAction.taken => Icons.schedule_rounded,
    ExerciseAction.editSets => Icons.format_list_numbered_rounded,
    ExerciseAction.editExercise => Icons.edit_outlined,
    ExerciseAction.note => Icons.edit_note_rounded,
    ExerciseAction.history => Icons.history_rounded,
    ExerciseAction.logging => Icons.tune_rounded,
    ExerciseAction.video => Icons.play_circle_outline_rounded,
    ExerciseAction.reorder => Icons.swap_vert_rounded,
    ExerciseAction.complete => Icons.check_circle_outline_rounded,
    ExerciseAction.reopen => Icons.undo_rounded,
    ExerciseAction.skip => Icons.skip_next_rounded,
    ExerciseAction.reset => Icons.restart_alt_rounded,
    ExerciseAction.remove => Icons.delete_outline_rounded,
  };

  /// What the action is called on [sheet] of [view]: the technique by its
  /// name, the notes with their count, the rest with the plan's words.
  String label(AppLocalizations l10n, WorkoutView view, ExerciseSheet sheet) =>
      switch (this) {
        ExerciseAction.technique => l10n.plan(
          view.techniqueOf(sheet)?.name ?? '',
        ),
        ExerciseAction.notes => l10n.notesCount(
          view.notes[sheet.exerciseId]?.length ?? 0,
        ),
        ExerciseAction.rest => l10n.restLabel(
          l10n.plan(sheet.slot?.restNote ?? ''),
        ),
        ExerciseAction.swap => l10n.actionSwap,
        ExerciseAction.taken => l10n.actionEquipmentTaken,
        ExerciseAction.editSets => l10n.actionEditSets,
        ExerciseAction.editExercise => l10n.exEdit,
        ExerciseAction.note => l10n.actionAddNote,
        ExerciseAction.history => l10n.actionExerciseHistory,
        ExerciseAction.logging => l10n.actionLogging,
        ExerciseAction.video => l10n.actionVideo,
        ExerciseAction.reorder => l10n.rtReorderExercises,
        ExerciseAction.complete => l10n.actionCompleteExercise,
        ExerciseAction.reopen => l10n.actionReopenExercise,
        ExerciseAction.skip =>
          sheet.isSkipped ? l10n.actionUnskip : l10n.actionSkip,
        ExerciseAction.reset => l10n.actionResetExercise,
        ExerciseAction.remove => l10n.actionRemoveFromWorkout,
      };

  /// [label] as it fits under the icon of a swiped card.
  String shortLabel(
    AppLocalizations l10n,
    WorkoutView view,
    ExerciseSheet sheet,
  ) => this == ExerciseAction.remove
      ? l10n.editRemoveExercise
      : label(l10n, view, sheet);

  Color color(AppPalette c) => switch (this) {
    ExerciseAction.technique => c.ex,
    ExerciseAction.rest => c.ac,
    ExerciseAction.swap ||
    ExerciseAction.taken ||
    ExerciseAction.editSets ||
    ExerciseAction.editExercise => c.bl,
    ExerciseAction.notes ||
    ExerciseAction.note ||
    ExerciseAction.logging => c.pu,
    ExerciseAction.video || ExerciseAction.history => c.ac,
    ExerciseAction.reorder => c.mu,
    ExerciseAction.complete || ExerciseAction.reopen => c.gr,
    ExerciseAction.skip => c.am,
    ExerciseAction.reset || ExerciseAction.remove => c.rd,
  };
}

/// The actions that make sense for [sheet] right now, in menu order.
/// [hasEntered]: a set row of it holds values typed and not ticked.
List<ExerciseAction> exerciseActionsOf(
  WorkoutView view,
  ExerciseSheet sheet, {
  bool hasEntered = false,
}) {
  final hasVideo = view.exercises[sheet.exerciseId]?.videoUrl != null;
  final isLogged = sheet.lines.any((line) => line.isLogged);
  // An exercise the lifter added to a program's workout exists by the
  // sets it was given: those are not something to reset.
  final hasAnything =
      sheet.isClosed ||
      isLogged ||
      (sheet.extraSets.isNotEmpty && !sheet.isOutsidePlan);
  final hasNotes = view.notes[sheet.exerciseId]?.isNotEmpty ?? false;
  return [
    if (view.techniqueOf(sheet) != null) ExerciseAction.technique,
    // A swap reaches into the plan from that workout on: not for a
    // finished one being corrected.
    if (sheet.slot != null && !view.isFinished) ExerciseAction.swap,
    // Another way for this workout only while somebody is on the machine.
    if (canSayTaken(view, sheet)) ExerciseAction.taken,
    // How the sets still to come are done: their types, effort and rest.
    if (sheet.slot != null && !view.isFinished) ExerciseAction.editSets,
    // One of the lifter's own exercises can be renamed right here; the
    // change is to the exercise, so it shows everywhere.
    if (view.exercises[sheet.exerciseId]?.canEdit ?? false)
      ExerciseAction.editExercise,
    // Ending an exercise early belongs to a workout in progress.
    if (!view.isFinished && canCompleteExercise(sheet, hasEntered: hasEntered))
      ExerciseAction.complete,
    if (!view.isFinished && sheet.isEndedEarly) ExerciseAction.reopen,
    if (sheet.slot != null && !sheet.isEndedEarly) ExerciseAction.skip,
    if (hasNotes) ExerciseAction.notes,
    ExerciseAction.note,
    // Every earlier workout of it, to glance at while training.
    ExerciseAction.history,
    // The plan's rest guidance starts a rest; a finished workout has none.
    if (sheet.slot?.restNote != null && !view.isFinished) ExerciseAction.rest,
    // The plan of a free workout is the workout's own to change; a
    // program's is changed in the program.
    if (view.isFree &&
        sheet.slot != null &&
        sheet.inputMode != SetInputMode.time &&
        sheet.inputMode != SetInputMode.distance)
      ExerciseAction.logging,
    if (hasVideo) ExerciseAction.video,
    if (canReorderWorkout(view)) ExerciseAction.reorder,
    if (hasAnything) ExerciseAction.reset,
    // Out of this workout only, logged or not: the program keeps it.
    if (canRemoveExercise(view, sheet)) ExerciseAction.remove,
  ];
}

Future<void> runExerciseAction(
  BuildContext context,
  WidgetRef ref, {
  required String workoutId,
  required ExerciseSheet sheet,
  required ExerciseAction action,
}) async {
  final l10n = AppLocalizations.of(context);
  final controller = ref.read(workoutProvider(workoutId).notifier);
  final view = ref.read(workoutProvider(workoutId)).value;
  if (view == null) return;
  switch (action) {
    case ExerciseAction.technique:
      final technique = view.techniqueOf(sheet);
      if (technique == null) return;
      await showTechniqueSheet(context, technique: technique, sheet: sheet);
    case ExerciseAction.notes:
      await showNotesSheet(
        context,
        workoutId: workoutId,
        exerciseId: sheet.exerciseId,
      );
    case ExerciseAction.rest:
      controller.startRest(sheet);
    case ExerciseAction.swap:
      await showAlternativesSheet(context, workoutId: workoutId, sheet: sheet);
    case ExerciseAction.taken:
      await showTakenSheet(context, workoutId: workoutId, sheet: sheet);
    case ExerciseAction.editSets:
      await editSetsOf(context, ref, workoutId: workoutId, sheet: sheet);
    case ExerciseAction.editExercise:
      final exercise = view.exercises[sheet.exerciseId];
      if (exercise == null) return;
      final saved = await showExerciseForm(context, exercise: exercise);
      // The workout shows the exercise as it loaded it: load it again.
      if (saved != null) await controller.write(() async {});
    case ExerciseAction.note:
      await showNoteEditor(
        context,
        workoutId: workoutId,
        exerciseId: sheet.exerciseId,
      );
    case ExerciseAction.history:
      await showExerciseHistorySheet(
        context,
        workoutId: workoutId,
        exerciseId: sheet.exerciseId,
      );
    case ExerciseAction.logging:
      final slot = sheet.slot;
      if (slot == null) return;
      final changed = await showLoggingSheet(context, slot);
      if (changed != null) {
        await controller.editPlan((plan) => updateSlot(plan, changed));
      }
    case ExerciseAction.video:
      await openExerciseVideo(ref, view.exercises[sheet.exerciseId]?.videoUrl);
    case ExerciseAction.reorder:
      await showReorderSheet(context, workoutId: workoutId);
    case ExerciseAction.complete:
      await controller.completeExercise(sheet);
    case ExerciseAction.reopen:
      await controller.reopenExercise(sheet);
    case ExerciseAction.skip:
      await controller.setSkipped(sheet, isSkipped: !sheet.isSkipped);
    case ExerciseAction.reset:
      final confirmed = await confirmAction(
        context,
        title: l10n.resetExerciseTitle,
        body: l10n.resetExerciseBody,
        confirmLabel: l10n.actionResetExercise,
        cancelLabel: l10n.sheetCancel,
      );
      if (confirmed) await controller.resetExercise(sheet);
    case ExerciseAction.remove:
      await removeFromWorkout(context, ref, workoutId: workoutId, sheet: sheet);
  }
}
