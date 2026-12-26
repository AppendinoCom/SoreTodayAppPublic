import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/model/exercise.dart';
import '../../domain/model/routine.dart';
import '../../domain/model/slot.dart';
import '../common/effort_shown.dart';
import '../common/layout/two_panes.dart';
import '../common/layout/window_shape.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/exercise_media/exercise_thumbnail.dart';
import '../program/program.dart';

/// The first exercises of the day planned, name and target, inside the
/// hero; the whole plan is a tap on the day's name.
class DayExerciseList extends ConsumerWidget {
  const DayExerciseList({
    required this.plan,
    required this.exercises,
    super.key,
  });

  final Routine plan;
  final Map<String, Exercise> exercises;

  /// How many of them fit above Start; a longer day ends with "and n more".
  static int shownIn(WindowShape shape) => switch (shape) {
    WindowShape.narrow => 3,
    WindowShape.wide => 6,
    WindowShape.tall => 10,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    // A program day or routine shows effort as it says itself.
    return EffortShown(
      isShown: effortShownFor(ref, plan.effort),
      child: _list(l10n, c, WindowShape.of(context)),
    );
  }

  Widget _row(AppLocalizations l10n, AppPalette c, Slot slot) =>
      _DayExerciseRow(
        name: exercises[slot.exerciseId]?.name ?? l10n.unknownExercise,
        exercise: exercises[slot.exerciseId],
        summary: SlotSummaryText(
          slot,
          style: AppText.caption.copyWith(color: c.mu),
        ),
      );

  Widget _list(AppLocalizations l10n, AppPalette c, WindowShape shape) {
    final shown = shownIn(shape);
    final hidden = plan.slots.length - shown;
    final rows = [
      for (final slot in plan.slots.take(shown)) _row(l10n, c, slot),
    ];
    // Read down the first column, then the second.
    final half = (rows.length + 1) ~/ 2;
    final isPaired = shape == WindowShape.tall && rows.length > 1;
    return Column(
      key: const ValueKey('today_day_exercises'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isPaired)
          SideBySide(
            start: Column(children: rows.sublist(0, half)),
            end: Column(children: rows.sublist(half)),
          )
        else
          ...rows,
        if (hidden > 0)
          Padding(
            padding: const EdgeInsets.only(left: 46, top: 2),
            child: Text(
              l10n.thMoreExercises(hidden),
              style: AppText.caption.copyWith(color: c.mu),
            ),
          ),
      ],
    );
  }
}

/// One exercise of the day: its picture (a still), name and target.
class _DayExerciseRow extends StatelessWidget {
  const _DayExerciseRow({
    required this.name,
    required this.exercise,
    required this.summary,
  });

  static const _picture = 36.0;

  final String name;

  /// `null` for an exercise the app does not know (any more).
  final Exercise? exercise;
  final Widget summary;

  @override
  Widget build(BuildContext context) {
    final exercise = this.exercise;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          if (exercise != null) ...[
            ExerciseThumbnail(
              key: ValueKey('today_thumb.${exercise.id}'),
              exercise: exercise,
              width: _picture,
              height: _picture,
              radius: 8,
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.cardTitleSm.copyWith(color: context.c.tx),
                ),
                summary,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
