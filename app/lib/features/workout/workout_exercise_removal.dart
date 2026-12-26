import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/workout_sheet.dart';
import '../../domain/workout_sheet/exercise_removal.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/notice/notice.dart';
import 'workout_controller.dart';
import 'workout_widgets.dart';

/// Takes [sheet] out of the workout from its card ("Remove from
/// workout"): right away when nothing of it is logged, after asking when
/// logged sets would go with it. Either way the notice offers Undo.
///
/// Removing is not skipping: a removed exercise was never part of the
/// session (see `removedSlotField`), and the program keeps it.
Future<void> removeFromWorkout(
  BuildContext context,
  WidgetRef ref, {
  required String workoutId,
  required ExerciseSheet sheet,
}) async {
  final l10n = AppLocalizations.of(context);
  final notices = Notices.of(context);
  final controller = ref.read(workoutProvider(workoutId).notifier);
  final view = ref.read(workoutProvider(workoutId)).value;
  if (view == null) return;
  final name = view.exercises[sheet.exerciseId]?.name ?? '';
  final logged = discardedSetCount(
    exercisesOfRemoval(
      view.workout,
      exerciseId: sheet.exerciseId,
      slotId: sheet.slot?.id,
    ),
  );
  if (logged > 0) {
    final confirmed = await confirmAction(
      context,
      title: l10n.removeExerciseTitle(name),
      body: l10n.removeExerciseBody(logged),
      confirmLabel: l10n.editRemoveExercise,
      cancelLabel: l10n.sheetCancel,
    );
    if (!confirmed) return;
  }
  final removed = await controller.removeExercise(sheet);
  if (removed == null) return;
  notices.undo(
    l10n.editExerciseRemoved(name),
    onUndo: () => controller.restoreExercise(removed),
  );
}
