import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/plan/edit/slot_patch.dart';
import '../../../domain/workout_sheet.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/choices/value_row.dart';
import '../../common/option_sheet.dart';
import '../../program/editor/slot_sheet.dart';
import '../workout_controller.dart';
import '../workout_slot_edits.dart';

/// Lets the lifter change how the exercise of [sheet] is done while
/// training it: its sets, their types and techniques, effort targets and
/// rest, with the controls of the routine editor. Once something changed
/// it asks, where the change could last, whether it is for today only
/// (the default, also when the question is left) or also for the routine
/// or program it came from.
Future<void> editSetsOf(
  BuildContext context,
  WidgetRef ref, {
  required String workoutId,
  required ExerciseSheet sheet,
}) async {
  final controller = ref.read(workoutProvider(workoutId).notifier);
  final view = ref.read(workoutProvider(workoutId)).value;
  final planned = controller.plannedSlotOf(sheet);
  if (view == null || planned == null) return;
  var edited = planned;
  await showSlotSheet(
    context,
    slot: planned,
    exerciseName: view.exercises[sheet.exerciseId]?.name ?? '',
    routineRule: view.plannedDay?.progression,
    isProgramDay: !view.isFree,
    showsEffort: view.tracksEffort,
    isLive: true,
    onChanged: (slot) => edited = slot,
  );
  if (!context.mounted || slotEditPatch(planned, edited).isEmpty) return;
  final reach = await controller.lastingReachOf(sheet);
  final lasting =
      reach != null &&
      context.mounted &&
      (await _askLasting(context, reach) ?? false);
  await controller.editSlot(sheet, edited, lasting: lasting);
}

/// Whether the change also goes to [reach]; `null` when the sheet was
/// left, which keeps it for today.
Future<bool?> _askLasting(BuildContext context, PlanEditReach reach) {
  final l10n = AppLocalizations.of(context);
  return pickOne<bool>(
    context,
    title: l10n.editScopeTitle,
    options: [
      SheetOption(false, l10n.editScopeToday),
      switch (reach) {
        PlanEditReach.routine => SheetOption(true, l10n.editScopeRoutine),
        PlanEditReach.program => SheetOption(
          true,
          l10n.editScopeProgram,
          detail: l10n.editScopeProgramDetail,
        ),
      },
    ],
    selected: false,
  );
}
