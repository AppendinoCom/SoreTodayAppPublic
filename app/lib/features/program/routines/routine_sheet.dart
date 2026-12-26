import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../domain/model/exercise.dart';
import '../../../domain/model/routine.dart';
import '../../../domain/plan/superset_places.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/exercise_media/exercise_thumbnail.dart';
import '../analysis/analysis_card.dart';
import '../analysis/analysis_subject.dart';
import '../editor/editor_parts.dart';
import '../plan_text.dart';
import '../slot_summary_text.dart';
import 'routine_actions.dart';
import '../../common/effort_shown.dart';
import '../../coaching/coaching.dart';

enum _Choice { start, edit }

/// Shows a routine laid out before it is trained: its exercises with their
/// sets, the button that starts it, and the way to its editor.
Future<void> openRoutine(
  BuildContext context,
  WidgetRef ref,
  Routine routine,
) async {
  final choice = await showEditorSheet<_Choice>(
    context,
    (context) => _RoutineSheet(routine),
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case _Choice.start:
      await startFreeWorkout(context, ref, routine: routine);
    case _Choice.edit:
      await context.push(routineEditorRoute(routine.id));
  }
}

class _RoutineSheet extends ConsumerWidget {
  const _RoutineSheet(this.routine);

  final Routine routine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
    return EffortShown(
      isShown: effortShownFor(ref, routine.effort),
      child: _form(
        context,
        l10n,
        exercises,
        managed: watchPlanManager(ref) != null,
      ),
    );
  }

  Widget _form(
    BuildContext context,
    AppLocalizations l10n,
    Map<String, Exercise> exercises, {
    required bool managed,
  }) {
    return SheetForm(
      title: l10n.routineName(routine.name),
      subtitle: routine.isRest ? null : describeDay(l10n, routine),
      footer: Row(
        children: [
          if (!managed) ...[
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(_Choice.edit),
                child: Text(l10n.editEdit),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            flex: 2,
            child: FilledButton(
              onPressed: routine.isRest
                  ? null
                  : () => Navigator.of(context).pop(_Choice.start),
              child: Text(l10n.rtStartWorkout),
            ),
          ),
        ],
      ),
      children: [
        if (routine.isRest)
          Text(
            l10n.rtRoutineEmptyBody,
            style: AppText.bodySm.copyWith(color: context.c.mu),
          ),
        SlotList(routine: routine, exercises: exercises),
        if (!routine.isRest) ...[
          const SizedBox(height: 12),
          AnalysisCard(subject: RoutineSubject(routine)),
        ],
      ],
    );
  }
}

/// The exercises of a routine, numbered, each with its sets in a line and
/// its place in a superset under them.
class SlotList extends StatelessWidget {
  const SlotList({required this.routine, required this.exercises, super.key});

  final Routine routine;
  final Map<String, Exercise> exercises;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final places = supersetPlaces(routine);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, slot) in routine.slots.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 26,
                  child: Text(
                    '${index + 1}',
                    style: AppText.counter.copyWith(color: c.li),
                  ),
                ),
                if (exercises[slot.exerciseId] case final exercise?) ...[
                  ExerciseThumbnail(
                    exercise: exercise,
                    width: 40,
                    height: 40,
                    radius: 10,
                    opensPicture: true,
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercises[slot.exerciseId]?.name ??
                            l10n.unknownExercise,
                        style: AppText.cardTitleSm.copyWith(color: c.tx),
                      ),
                      SlotSummaryText(
                        slot,
                        style: AppText.caption.copyWith(color: c.mu),
                      ),
                      if (places[slot.id] case final place?)
                        Text(
                          l10n.supersetLabel(place),
                          style: AppText.caption.copyWith(color: c.mu),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
