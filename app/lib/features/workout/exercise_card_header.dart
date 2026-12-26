import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/exercise_photo_providers.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/cardio/cardio_progress.dart';
import '../../domain/model/slot.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/workout_sheet.dart';
import '../../domain/workout_sheet/sheet_tips.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/formatting.dart';
import '../common/cardio_text.dart';
import '../common/choices/action_sheet.dart';
import '../common/effort_text.dart';
import '../common/exercise_media/exercise_media_sheet.dart';
import '../common/exercise_media/exercise_motions.dart';
import '../common/exercise_video.dart';
import '../common/percent_text.dart';
import 'exercise_actions.dart';
import 'exercise_card_thumb.dart';
import 'set_drafts.dart';
import 'sheets/technique_sheet.dart';
import 'tips/tip_providers.dart';
import 'workout_controller.dart';
import 'workout_text.dart';
import 'workout_widgets.dart';

/// Where an exercise stands in its superset: `position` of `total`.
typedef SupersetPlace = ({int position, int total});

/// The always-visible part of an exercise card: its picture with its
/// number or state, name, plan in a line with its badges, "x/y" sets and
/// the menu.
class ExerciseCardHeader extends ConsumerWidget {
  const ExerciseCardHeader({
    required this.sheet,
    required this.view,
    required this.number,
    required this.isOpen,
    required this.onToggle,
    required this.onOpenExercise,
    required this.onAction,
    this.supersetPlace,
    super.key,
  });

  final ExerciseSheet sheet;
  final WorkoutView view;
  final int number;
  final bool isOpen;
  final VoidCallback onToggle;

  /// A tap on the name of an open card.
  final VoidCallback onOpenExercise;
  final ValueChanged<ExerciseAction>? onAction;
  final SupersetPlace? supersetPlace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final exercise = view.exercises[sheet.exerciseId];
    final name = exercise?.name ?? l10n.unknownExercise;
    final title = Text(
      name,
      maxLines: isOpen ? 3 : 2,
      overflow: TextOverflow.ellipsis,
      style: AppText.cardTitle.copyWith(color: c.tx),
    );
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 0, 8),
        child: Row(
          children: [
            _Picture(sheet: sheet, view: view, number: number, isOpen: isOpen),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isOpen)
                    GestureDetector(onTap: onOpenExercise, child: title)
                  else
                    title,
                  const SizedBox(height: 2),
                  _PlanLine(
                    sheet: sheet,
                    view: view,
                    supersetPlace: supersetPlace,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            if (cardioPhasesOfSheet(sheet) case final phases?)
              Text(
                _blocksText(l10n, CardioDone.of(phases)),
                key: const Key('exercise_card_blocks'),
                style: AppText.counter.copyWith(
                  color: sheet.isComplete || sheet.isEndedEarly ? c.gr : c.mu,
                ),
              )
            else if (sheet.totalCount > 0)
              Text(
                l10n.setsDone(sheet.doneCount, sheet.totalCount),
                style: AppText.counter.copyWith(
                  color: sheet.isComplete || sheet.isEndedEarly ? c.gr : c.mu,
                ),
              ),
            if (onAction == null)
              const SizedBox(width: 12)
            else
              _Menu(sheet: sheet, view: view, onAction: onAction!),
          ],
        ),
      ),
    );
  }
}

String _blocksText(AppLocalizations l10n, CardioDone done) =>
    l10n.cardioBlocksShort(done.blocksDone, done.blocks);

/// The exercise's picture. On an open card a tap shows it large: the
/// lifter's own photo, else its movement, otherwise the video.
class _Picture extends ConsumerWidget {
  const _Picture({
    required this.sheet,
    required this.view,
    required this.number,
    required this.isOpen,
  });

  final ExerciseSheet sheet;
  final WorkoutView view;
  final int number;
  final bool isOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final exercise = view.exercises[sheet.exerciseId];
    final thumb = ExerciseCardThumb(
      exercise: exercise,
      sheet: sheet,
      number: number,
      isOpen: isOpen,
    );
    if (!isOpen || exercise == null) return thumb;
    // Behind a tap, so nothing plays under the lifter's thumb unasked.
    final photo = watchExercisePhoto(ref, exercise);
    final motion = watchExerciseMotion(ref, exercise);
    final hasPicture = photo != null || motion != null;
    final videoUrl = exercise.videoUrl;
    if (!hasPicture && videoUrl == null) return thumb;
    return Tooltip(
      key: ValueKey(hasPicture ? 'exercise_card_media' : 'exercise_card_video'),
      message: photo != null
          ? l10n.exPhotoShow
          : motion != null
          ? l10n.mediaShow
          : l10n.actionVideo,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: hasPicture
            ? () => showExerciseMediaSheet(
                context,
                exercise: exercise,
                photo: photo,
                motion: motion,
              )
            : () => openExerciseVideo(ref, videoUrl),
        child: thumb,
      ),
    );
  }
}

/// The badges of the exercise and its plan in a line: `ALT`, `SS 1/2`,
/// `SKIPPED`, the technique (a tap explains it), `3 × 6-8 · RIR 1-2`.
class _PlanLine extends ConsumerWidget {
  const _PlanLine({
    required this.sheet,
    required this.view,
    required this.supersetPlace,
  });

  final ExerciseSheet sheet;
  final WorkoutView view;
  final SupersetPlace? supersetPlace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final slot = sheet.slot;
    final technique = view.techniqueOf(sheet);
    final plan = slot == null
        ? l10n.outsidePlan
        : planSummary(
            l10n,
            slot,
            percent: _percentText(ref, l10n),
            scale: ref.watch(effortScaleProvider),
            distance: ref.watch(distanceUnitProvider),
          );
    return Wrap(
      spacing: 6,
      runSpacing: 3,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (view.isAlternative(sheet))
          TagBadge(l10n.badgeAlternative, color: c.bl),
        if (supersetPlace case final place?)
          TagBadge(
            l10n.badgeSuperset(place.position, place.total),
            color: c.pu,
          ),
        if (sheet.isSkipped) TagBadge(l10n.badgeSkipped, color: c.am),
        if (sheet.isEndedEarly) TagBadge(l10n.badgeCompleted, color: c.gr),
        if (technique != null)
          GestureDetector(
            onTap: () =>
                showTechniqueSheet(context, technique: technique, sheet: sheet),
            child: TagBadge(l10n.plan(technique.name), color: c.ex),
          ),
        if (plan.isNotEmpty)
          Text(
            unbroken(plan),
            // A cardio session's blocks and total may take a third line,
            // so its total is never cut; a lifting plan keeps to two.
            maxLines: slot?.inputMode == SetInputMode.distance ? 3 : 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.secondary.copyWith(color: c.mu),
          ),
      ],
    );
  }

  /// The percentages of the plan with what they come to, a maximum of
  /// another exercise by its name.
  PercentText _percentText(WidgetRef ref, AppLocalizations l10n) {
    final maxId = percentMaxIdOf(sheet);
    if (maxId == null) return (percent) => percentText(l10n, percent);
    final key = (workoutId: view.workout.id, sheetKey: sheet.key);
    final load = ref.watch(sheetPercentLoadProvider(key));
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final maxName = maxId == sheet.exerciseId
        ? null
        : ref.watch(exerciseCatalogueProvider).value?[maxId]?.name;
    return (percent) => percentText(
      l10n,
      percent,
      load: load,
      unit: prefs.weightUnit,
      maxName: maxName,
    );
  }
}

class _Menu extends ConsumerWidget {
  const _Menu({
    required this.sheet,
    required this.view,
    required this.onAction,
  });

  final ExerciseSheet sheet;
  final WorkoutView view;
  final ValueChanged<ExerciseAction> onAction;

  static bool _isDestructive(ExerciseAction action) =>
      action == ExerciseAction.reset || action == ExerciseAction.remove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ActionSheetButton<ExerciseAction>(
      tooltip: l10n.exerciseMenu,
      title: view.exercises[sheet.exerciseId]?.name,
      onSelected: onAction,
      // Read when the sheet opens: what the set rows hold right now.
      actions: () => [
        for (final action in exerciseActionsOf(
          view,
          sheet,
          hasEntered: ref
              .read(setDraftsProvider(view.workout.id))
              .hasEntered(sheet.key),
        ))
          SheetAction(
            value: action,
            icon: action.icon,
            label: action.label(l10n, view, sheet),
            isDestructive: _isDestructive(action),
          ),
      ],
    );
  }
}
