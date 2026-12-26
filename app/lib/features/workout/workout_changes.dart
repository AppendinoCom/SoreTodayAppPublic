import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/model/exercise.dart';
import '../../domain/workout_sheet.dart';
import '../../domain/workout_sheet/sheet_order.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/reorder_parts.dart';
import '../common/sentence_case.dart';
import 'workout_controller.dart';
import 'workout_widgets.dart';

/// Lets the lifter pick an exercise and puts it at the end of the workout.
Future<void> addExerciseToWorkout(
  BuildContext context,
  WidgetRef ref,
  String workoutId,
) async {
  final id = await context.push<String>(exercisePickerRoute);
  if (id == null || !context.mounted) return;
  // The catalogue is read again: the exercise may have just been made.
  final exercises = await ref.read(exerciseCatalogueProvider.future);
  if (!context.mounted) return;
  await ref
      .read(workoutProvider(workoutId).notifier)
      .addExercise(exercises[id] ?? Exercise(id: id, name: id));
}

/// Throws a workout away after asking, and leaves its screen.
Future<void> discardWorkout(
  BuildContext context,
  WidgetRef ref,
  String workoutId,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await confirmAction(
    context,
    title: l10n.rtDiscardWorkoutTitle,
    body: l10n.rtDiscardWorkoutBody,
    confirmLabel: l10n.rtDiscardWorkout,
    cancelLabel: l10n.sheetCancel,
  );
  if (!confirmed || !context.mounted) return;
  final router = GoRouter.of(context);
  await ref.read(workoutProvider(workoutId).notifier).discard();
  // Opened from a link or restored, the workout may have nothing below it.
  router.canPop() ? router.pop() : router.go(todayRoute);
}

/// Whether the exercises of the workout can be put in another order: it is
/// not finished and has more than one row to move.
bool canReorderWorkout(WorkoutView view) =>
    !view.isFinished && reorderBlocks(view.sheets).length > 1;

/// The exercises of a workout as a list to drag into another order. A
/// superset moves as one row; what is logged stays with its exercise.
Future<void> showReorderSheet(
  BuildContext context, {
  required String workoutId,
}) => showAppSheet<void>(
  context,
  (context) => _ReorderSheet(workoutId: workoutId),
);

class _ReorderSheet extends ConsumerStatefulWidget {
  const _ReorderSheet({required this.workoutId});

  final String workoutId;

  @override
  ConsumerState<_ReorderSheet> createState() => _ReorderSheetState();
}

class _ReorderSheetState extends ConsumerState<_ReorderSheet> {
  /// The rows as the lifter has dragged them; the workout follows.
  late final List<List<ExerciseSheet>> _blocks = reorderBlocks(
    ref.read(workoutProvider(widget.workoutId)).value?.sheets ?? const [],
  );

  void _move(int from, int to) {
    final places = placesAfterMove(_blocks, from, to);
    setState(() {
      final block = _blocks.removeAt(from);
      _blocks.insert(to.clamp(0, _blocks.length), block);
    });
    ref.read(workoutProvider(widget.workoutId).notifier).orderExercises(places);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final exercises =
        ref.watch(workoutProvider(widget.workoutId)).value?.exercises ??
        const <String, Exercise>{};
    return SheetFrame(
      title: l10n.rtReorderExercises,
      subtitle: l10n.rtReorderHint,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: ReorderableListView.builder(
              shrinkWrap: true,
              buildDefaultDragHandles: false,
              itemCount: _blocks.length,
              onReorderStart: feelPickUp,
              proxyDecorator: liftDraggedRow,
              onReorderItem: _move,
              itemBuilder: (context, index) {
                final block = _blocks[index];
                return Padding(
                  key: ValueKey(sheetPlace(block.first)),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _ReorderRow(
                    index: index,
                    block: block,
                    names: [
                      for (final sheet in block)
                        exercises[sheet.exerciseId]?.name ??
                            l10n.unknownExercise,
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.sheetDone),
          ),
        ],
      ),
    );
  }
}

/// One row of the reorder list: an exercise, or the exercises of a
/// superset under its label.
class _ReorderRow extends StatelessWidget {
  const _ReorderRow({
    required this.index,
    required this.block,
    required this.names,
  });

  final int index;
  final List<ExerciseSheet> block;
  final List<String> names;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final isSuperset = block.length > 1;
    final isDone = block.every((sheet) => sheet.isSettled);
    return Material(
      color: isSuperset ? c.pu.withValues(alpha: 0.08) : c.inputBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.option),
        side: BorderSide(
          color: isSuperset ? c.pu.withValues(alpha: 0.35) : c.bd,
        ),
      ),
      child: Row(
        children: [
          ReorderHandle(index: index),
          Expanded(
            child: LongPressToReorder(
              index: index,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 12, 14, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isSuperset)
                            Text(
                              l10n.supersetGroupLabel.upperIn(context),
                              style: AppText.eyebrow.copyWith(color: c.pu),
                            ),
                          for (final name in names)
                            Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.bodyLg.copyWith(
                                color: isDone ? c.mu : c.tx,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (isDone)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Icon(
                          Icons.check_circle_rounded,
                          size: 20,
                          color: c.ac,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
