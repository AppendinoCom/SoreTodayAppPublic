import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../data/routine_repository.dart';
import '../../../domain/model/routine.dart';
import '../../../domain/plan/day_estimate.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/formatting.dart';
import '../run_widgets.dart';
import '../sharing/plan_share_actions.dart';
import '../../common/choices/action_sheet.dart';
import 'routine_actions.dart';
import 'routine_sheet.dart';
import '../../coaching/coaching.dart';

/// A routine in one line: `5 exercises · 15 sets`.
String describeRoutine(AppLocalizations l10n, Routine routine) => [
  l10n.exerciseCount(routine.slots.length),
  if (countWorkSets(routine) case final sets when sets > 0) l10n.setCount(sets),
].join(' · ');

enum _RoutineAction { edit, duplicate, move, share, delete }

/// One of the lifter's routines: what is in it, the button that starts a
/// workout from it, and a menu for the rest. A tap shows the whole of it.
/// With [reorderIndex] it has a handle to drag it by in its list.
class RoutineCard extends ConsumerWidget {
  const RoutineCard({
    required this.entry,
    this.reorderIndex,
    this.onMoveToFolder,
    super.key,
  });

  final StoredRoutine entry;
  final int? reorderIndex;

  /// Offers "Move to folder" in the menu when given.
  final VoidCallback? onMoveToFolder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final routine = entry.routine;
    final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
    final names = [
      for (final slot in routine.slots)
        exercises[slot.exerciseId]?.name ?? l10n.unknownExercise,
    ].join(', ');
    final last = entry.lastTrainedAt;
    // While a coach manages the plan the lifter starts and shares routines.
    final managed = watchPlanManager(ref) != null;
    final index = managed ? null : reorderIndex;
    return SurfaceCard(
      padding: EdgeInsets.fromLTRB(index == null ? 16 : 0, 12, 4, 12),
      onTap: () => openRoutine(context, ref, routine),
      child: Row(
        children: [
          if (index != null)
            ReorderableDragStartListener(
              index: index,
              child: Semantics(
                label: l10n.editDragHandle,
                child: SizedBox(
                  width: 40,
                  height: 48,
                  child: Icon(Icons.drag_indicator_rounded, color: c.li),
                ),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.routineName(routine.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    describeRoutine(l10n, routine),
                    if (last != null)
                      l10n.rtLastTrained(formatDay(last, l10n.localeName)),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption.copyWith(color: c.mu),
                ),
                if (names.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    names,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          CompactButton(
            label: l10n.rtStart,
            onPressed: routine.isRest
                ? null
                : () => startFreeWorkout(context, ref, routine: routine),
          ),
          ActionSheetButton<_RoutineAction>(
            tooltip: l10n.rtRoutineOptions,
            title: l10n.routineName(routine.name),
            onSelected: (action) => switch (action) {
              _RoutineAction.edit => context.push(
                routineEditorRoute(routine.id),
              ),
              _RoutineAction.duplicate => duplicateRoutine(
                context,
                ref,
                routine,
              ),
              _RoutineAction.move => onMoveToFolder?.call(),
              _RoutineAction.share => shareRoutines(context, ref, {routine.id}),
              _RoutineAction.delete => deleteRoutine(context, ref, routine),
            },
            actions: () => [
              if (!managed) ...[
                SheetAction(
                  value: _RoutineAction.edit,
                  icon: Icons.edit_outlined,
                  label: l10n.editEdit,
                ),
                SheetAction(
                  value: _RoutineAction.duplicate,
                  icon: Icons.copy_rounded,
                  label: l10n.editDuplicate,
                ),
                if (onMoveToFolder != null)
                  SheetAction(
                    value: _RoutineAction.move,
                    icon: Icons.drive_file_move_outline,
                    label: l10n.rtMoveToFolder,
                  ),
              ],
              SheetAction(
                value: _RoutineAction.share,
                icon: Icons.ios_share_rounded,
                label: l10n.shareAction,
              ),
              if (!managed)
                SheetAction(
                  value: _RoutineAction.delete,
                  icon: Icons.delete_outline_rounded,
                  label: l10n.rtDeleteRoutine,
                  isDestructive: true,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
