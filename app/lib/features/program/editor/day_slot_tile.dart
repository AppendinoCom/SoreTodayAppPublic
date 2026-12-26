import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/model/exercise.dart';
import '../../../domain/model/slot.dart';
import '../../../domain/plan/slot_summary.dart';
import '../../common/formatting.dart';
import '../../common/effort_text.dart';
import '../../common/exercise_media/exercise_thumbnail.dart';
import '../../common/rule_names.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../plan_percent.dart';
import '../plan_text.dart';
import '../run_widgets.dart';
import '../../common/choices/action_sheet.dart';
import 'editor_tile.dart';
import '../../../domain/plan/without_effort.dart';
import '../../common/effort_shown.dart';

enum _SlotAction { sets, replace, editExercise, group, ungroup, remove }

/// One exercise of the day being edited. A tap opens its sets, the handle
/// drags it, a swipe to the left takes it out and the menu holds the rest.
class DaySlotTile extends ConsumerWidget {
  const DaySlotTile({
    required this.index,
    required this.slot,
    required this.name,
    required this.canGroup,
    this.exercise,
    required this.onTap,
    required this.onReplace,
    required this.onRemove,
    required this.onGroup,
    required this.onUngroup,
    this.onEditExercise,
    super.key,
  });

  final int index;
  final Slot slot;
  final String name;

  /// The exercise of the slot, for its picture; none while unknown.
  final Exercise? exercise;

  /// There is an exercise below it to make a superset with.
  final bool canGroup;
  final VoidCallback onTap;
  final VoidCallback onReplace;
  final VoidCallback onRemove;
  final VoidCallback onGroup;
  final VoidCallback onUngroup;

  /// Opens the form of the exercise itself; only for one of the lifter's
  /// own ([Exercise.canEdit]).
  final VoidCallback? onEditExercise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final group = slot.supersetGroup;
    final scale = ref.watch(effortScaleProvider);
    return Dismissible(
      key: ValueKey('swipe.${slot.id}'),
      direction: DismissDirection.endToStart,
      background: const SwipeAwayBackground(),
      onDismissed: (_) => onRemove(),
      child: EditorTile(
        index: index,
        title: name,
        leading: exercise == null
            ? null
            : ExerciseThumbnail(
                exercise: exercise!,
                width: 44,
                height: 44,
                radius: 10,
              ),
        detail: unbroken(
          describeSlot(
            l10n,
            SlotSummary.of(
              effortShown(context, ref) ? slot : withoutEffortTargets(slot),
            ),
            percent: watchPercentText(ref, l10n, slot),
            scale: scale,
          ),
        ),
        onTap: onTap,
        tags: [
          if (slot.progression case final rule?)
            TagPill(
              ruleName(l10n, rule),
              icon: Icons.trending_up_rounded,
              color: c.acd,
              tint: c.acl,
            ),
          if (group != null)
            TagPill(
              l10n.supersetLabel(group),
              icon: Icons.link_rounded,
              color: c.pu,
              tint: c.pu.withValues(alpha: 0.12),
            ),
        ],
        trailing: ActionSheetButton<_SlotAction>(
          tooltip: l10n.editExerciseOptions,
          onSelected: (action) => switch (action) {
            _SlotAction.sets => onTap(),
            _SlotAction.replace => onReplace(),
            _SlotAction.editExercise => onEditExercise?.call(),
            _SlotAction.group => onGroup(),
            _SlotAction.ungroup => onUngroup(),
            _SlotAction.remove => onRemove(),
          },
          actions: () => [
            SheetAction(
              value: _SlotAction.sets,
              icon: Icons.tune_rounded,
              label: l10n.editSets,
            ),
            SheetAction(
              value: _SlotAction.replace,
              icon: Icons.swap_horiz_rounded,
              label: l10n.editReplaceExercise,
            ),
            if (onEditExercise != null && (exercise?.canEdit ?? false))
              SheetAction(
                value: _SlotAction.editExercise,
                icon: Icons.edit_outlined,
                label: l10n.exEdit,
              ),
            if (canGroup)
              SheetAction(
                value: _SlotAction.group,
                icon: Icons.link_rounded,
                label: l10n.editSupersetWithNext,
              ),
            if (group != null)
              SheetAction(
                value: _SlotAction.ungroup,
                icon: Icons.link_off_rounded,
                label: l10n.editLeaveSuperset,
              ),
            SheetAction(
              value: _SlotAction.remove,
              icon: Icons.delete_outline_rounded,
              label: l10n.editRemoveExercise,
              isDestructive: true,
            ),
          ],
        ),
      ),
    );
  }
}
