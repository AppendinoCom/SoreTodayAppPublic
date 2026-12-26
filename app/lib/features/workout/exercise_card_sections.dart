import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../domain/model/planned_set.dart';
import '../../domain/rest/rest_rules.dart';
import '../../domain/workout_sheet.dart';
import '../../domain/workout_sheet/sheet_progress.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/sentence_case.dart';
import 'workout_controller.dart';
import 'workout_text.dart';
import 'workout_widgets.dart';

/// The name of a group of sets, with the buttons that add and remove sets
/// of its kind where that is allowed.
class SetSectionHead extends ConsumerWidget {
  const SetSectionHead({
    required this.workoutId,
    required this.sheet,
    required this.view,
    required this.lines,
    required this.canAddSets,
    required this.isReadOnly,
    super.key,
  });

  final String workoutId;
  final ExerciseSheet sheet;
  final WorkoutView view;
  final List<SetLine> lines;

  /// The setting that lets a lifter add working sets is on.
  final bool canAddSets;
  final bool isReadOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final controller = ref.read(workoutProvider(workoutId).notifier);
    final type = lines.last.type;
    final isExtension = lines.first.isExtension;
    final name = isExtension
        ? l10n.plan(view.techniqueOf(sheet)?.name ?? setSectionName(l10n, type))
        : setSectionName(l10n, type);
    // Working sets grow when the lifter allows it in the settings; set
    // extensions when the plan itself does (myo-reps).
    // What the lifter put together themselves is theirs to change: the
    // sets of a free workout, and of an exercise added to a program's.
    final isOwn = view.isFree ? sheet.slot != null : sheet.isOutsidePlan;
    final canChange = !isReadOnly && (sheet.slot != null || isOwn);
    final addable = !canChange
        ? null
        : isOwn
        ? type
        : isExtension
        ? lines
              .lastWhereOrNull((line) => line.planned?.allowExtraSets ?? false)
              ?.type
        : type == SetType.working && canAddSets
        ? type
        : null;
    // The last set of an exercise stays: without one there is nothing
    // left to train, and the exercise itself can be taken out instead.
    final removable = !canChange
        ? null
        : isOwn && view.isFree
        ? (sheet.lines.length > 1 ? type : null)
        : isOwn && sheet.lines.length < 2
        ? null
        : lines
              .lastWhereOrNull((line) => (sheet.extraSets[line.type] ?? 0) > 0)
              ?.type;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name.upperIn(context),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.eyebrow.copyWith(
                color: isExtension ? setTypeColor(context, type) : c.mu,
              ),
            ),
          ),
          if (removable != null)
            RoundIconButton(
              icon: Icons.remove_rounded,
              tooltip: l10n.removeSet,
              onTap: () => controller.removeAddedSet(sheet, removable),
            ),
          if (removable != null && addable != null) const SizedBox(width: 8),
          if (addable != null)
            RoundIconButton(
              icon: Icons.add_rounded,
              tooltip: l10n.addSet,
              onTap: () => controller.addSet(sheet, addable),
            ),
        ],
      ),
    );
  }
}

/// What to do after the sets: rest, skip, or move on.
class NextSteps extends ConsumerWidget {
  const NextSteps({
    required this.workoutId,
    required this.sheet,
    required this.view,
    super.key,
  });

  final String workoutId;
  final ExerciseSheet sheet;
  final WorkoutView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final controller = ref.read(workoutProvider(workoutId).notifier);
    final next = nextSheetKey(view.sheets, sheet.key);
    final hasNext = next != null && next != sheet.key;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 10, 6, 0),
      child: PillLine(
        children: [
          ActionPill(
            label: l10n.startRest(
              formatClock(Duration(seconds: manualRest(sheet).seconds)),
            ),
            icon: Icons.timer_outlined,
            onTap: () => controller.startRest(sheet),
          ),
          if (sheet.isSettled && hasNext)
            ActionPill(
              label: l10n.nextExercise,
              icon: Icons.arrow_downward_rounded,
              color: c.ac,
              isFilled: true,
              onTap: () => controller.open(next),
            )
          else if (sheet.slot != null &&
              !sheet.isComplete &&
              !sheet.isEndedEarly)
            ActionPill(
              label: sheet.isSkipped ? l10n.actionUnskip : l10n.skipExercise,
              icon: Icons.skip_next_rounded,
              color: c.am,
              onTap: () =>
                  controller.setSkipped(sheet, isSkipped: !sheet.isSkipped),
            ),
        ],
      ),
    );
  }
}
