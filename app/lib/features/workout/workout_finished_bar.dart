import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../l10n/generated/app_localizations.dart';
import 'sheets/workout_times_sheet.dart';
import 'workout_controller.dart';

/// Under a finished workout: its summary, and the ways to change it. "Edit"
/// corrects it while it stays finished (its date and length kept);
/// "Reopen" carries on training and is offered only on the day it was
/// done, since finishing again dates its end to that moment.
class WorkoutFinishedBar extends ConsumerWidget {
  const WorkoutFinishedBar({
    required this.workoutId,
    required this.view,
    required this.onSummary,
    super.key,
  });

  final String workoutId;
  final WorkoutView view;
  final VoidCallback onSummary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final controller = ref.read(workoutProvider(workoutId).notifier);
    final color = view.isEditing ? c.ac : c.gr;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadii.cardSm),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      // The title keeps its whole words: when it and the buttons do not
      // fit on one line, the buttons move under it.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  view.isEditing
                      ? Icons.edit_rounded
                      : Icons.check_circle_rounded,
                  color: color,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Text(
                  view.isEditing ? l10n.workoutEditing : l10n.workoutFinished,
                  key: const Key('workout_finished_title'),
                  style: AppText.cardTitleSm.copyWith(color: c.tx),
                ),
              ],
            ),
          ),
          Wrap(
            children: [
              if (view.isEditing) ...[
                TextButton(
                  key: const Key('workout_times'),
                  onPressed: () => showWorkoutTimesSheet(
                    context,
                    workoutId: workoutId,
                    view: view,
                  ),
                  child: Text(l10n.workoutTimesAction),
                ),
                TextButton(
                  key: const Key('workout_edit_done'),
                  onPressed: () => controller.setEditing(false),
                  child: Text(l10n.workoutEditDone),
                ),
              ] else ...[
                TextButton(
                  onPressed: onSummary,
                  child: Text(l10n.summaryTitle),
                ),
                TextButton(
                  key: const Key('workout_edit'),
                  onPressed: () => controller.setEditing(true),
                  child: Text(l10n.workoutEdit),
                ),
                if (_isToday(view, ref.read(clockProvider)()))
                  TextButton(
                    onPressed: controller.reopen,
                    child: Text(l10n.reopenWorkout),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  static bool _isToday(WorkoutView view, DateTime now) {
    final end = (view.workout.completedAt ?? view.workout.startedAt).toLocal();
    final today = now.toLocal();
    return end.year == today.year &&
        end.month == today.month &&
        end.day == today.day;
  }
}

/// Opens a workout straight in edit mode when [isEditing] (History's "Edit").
class EditOnOpen extends ConsumerStatefulWidget {
  const EditOnOpen({
    required this.workoutId,
    required this.isEditing,
    required this.child,
    super.key,
  });

  final String workoutId;
  final bool isEditing;
  final Widget child;

  @override
  ConsumerState<EditOnOpen> createState() => _EditOnOpenState();
}

class _EditOnOpenState extends ConsumerState<EditOnOpen> {
  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      ref.read(workoutProvider(widget.workoutId).notifier).setEditing(true);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
