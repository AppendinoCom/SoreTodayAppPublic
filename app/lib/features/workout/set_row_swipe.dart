import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../../app/theme.dart';
import '../../domain/workout_sheet.dart';
import '../../domain/workout_sheet/set_duplicate.dart';
import '../../domain/workout_sheet/set_removal.dart';
import '../../l10n/generated/app_localizations.dart';
import 'set_drafts.dart';
import 'set_prefills.dart';
import 'workout_controller.dart';
import '../common/notice/notice.dart';

/// A set row of a live workout that a sideways swipe acts on. To the
/// right: Duplicate, a set of the same kind after the ones of its kind,
/// starting from this row's load and count. To the left: a red Remove that
/// takes the set out of today's workout. A full swipe acts at once; a
/// logged set that was removed can be put back from the message that
/// follows.
///
/// The last set that counts cannot be swiped away (see [canRemoveLine]);
/// the exercise's menu skips or removes the exercise instead.
class SetRowSwipe extends ConsumerWidget {
  const SetRowSwipe({
    required this.workoutId,
    required this.sheet,
    required this.line,
    required this.child,
    super.key,
  });

  final String workoutId;
  final ExerciseSheet sheet;
  final SetLine line;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    Future<void> remove() async {
      final notices = Notices.of(context);
      final controller = ref.read(workoutProvider(workoutId).notifier);
      final removed = await controller.removeSetFromWorkout(sheet, line);
      if (removed == null || !removed.wasLogged) return;
      notices.undo(
        l10n.setRemoved,
        onUndo: () => controller.restoreSet(removed),
      );
    }

    Future<void> duplicate() => duplicateSet(ref, workoutId, sheet, line);

    Widget action(
      String label,
      Color color,
      Color onColor,
      IconData? icon,
      VoidCallback onPressed,
    ) => CustomSlidableAction(
      onPressed: (_) => onPressed(),
      backgroundColor: color,
      foregroundColor: onColor,
      borderRadius: BorderRadius.circular(AppRadii.cardSm),
      padding: EdgeInsets.zero,
      child: _ActionLabel(label: label, color: onColor, icon: icon),
    );

    final duplicatePane = ActionPane(
      motion: const BehindMotion(),
      extentRatio: 0.32,
      dismissible: DismissiblePane(
        onDismissed: () {},
        closeOnCancel: true,
        // The row stays: the copy comes in after it.
        confirmDismiss: () async {
          await duplicate();
          return false;
        },
      ),
      children: [
        action(
          l10n.duplicateSetSwipe,
          c.ac,
          c.onAccent,
          Icons.copy_rounded,
          duplicate,
        ),
      ],
    );
    final removePane = !canRemoveLine(sheet, line)
        ? null
        : ActionPane(
            motion: const BehindMotion(),
            extentRatio: 0.28,
            dismissible: DismissiblePane(onDismissed: remove),
            children: [
              action(l10n.removeSetSwipe, c.rd, Colors.white, null, remove),
            ],
          );
    return Slidable(
      key: ValueKey('swipe-${sheet.key}-${line.type.name}-${line.index}'),
      groupTag: '$workoutId/sets',
      startActionPane: duplicatePane,
      endActionPane: removePane,
      child: child,
    );
  }
}

/// Puts a copy of [line] in after the sets of its kind: the same kind and
/// target, starting from the row's logged or typed load and count, not
/// done. The watch hears of it through the workout's next state.
Future<void> duplicateSet(
  WidgetRef ref,
  String workoutId,
  ExerciseSheet sheet,
  SetLine line,
) async {
  final typed = ref
      .read(setDraftsProvider(workoutId))
      .of(sheet.key)[(type: line.type, index: line.index)]
      ?.typed;
  final values = duplicateValuesOf(line, typed: typed);
  if (values != null) {
    ref.read(setPrefillsProvider(workoutId)).put(sheet.key, (
      type: line.type,
      index: setPlacesOf(sheet, line.type),
    ), values);
  }
  await ref.read(workoutProvider(workoutId).notifier).addSet(sheet, line.type);
}

class _ActionLabel extends StatelessWidget {
  const _ActionLabel({required this.label, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      maxLines: 1,
      style: AppText.tab.copyWith(color: color),
    );
    final glyph = icon;
    if (glyph == null) return text;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(glyph, size: 18, color: color),
        const SizedBox(height: 2),
        text,
      ],
    );
  }
}
