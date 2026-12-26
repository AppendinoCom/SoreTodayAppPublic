import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../data/routine_providers.dart';
import '../../../data/workout_starter.dart';
import '../../../domain/model/routine.dart';
import '../../../domain/model/slot.dart';
import '../../../domain/model/workout.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/open_workout_sheet.dart';
import '../editor/edit_session.dart';
import '../plans_segment.dart';
import '../run_actions.dart';
import '../run_state.dart';

/// Starts a workout outside the program and opens it: from [routine], or
/// an empty one to fill as the lifter goes.
///
/// A free workout still in progress is not left behind unnoticed: one with
/// nothing logged gives way, one with sets is offered to continue first
/// (see `makeWayForFreeWorkout`).
///
/// [isStored] off says [routine] is no routine of the lifter's (a past
/// workout to do again), so the workout does not point at it.
Future<void> startFreeWorkout(
  BuildContext context,
  WidgetRef ref, {
  Routine? routine,
  bool isStored = true,
}) async {
  final before = await makeWayForFreeWorkout(context, ref);
  if (!context.mounted) return;
  switch (before) {
    case StartNothing():
      return;
    case ResumeOpenWorkout(:final workoutId):
      return _open(context, ref, workoutId);
    case StartNewWorkout():
      break;
  }
  final id = await ref
      .read(workoutStarterProvider)
      .start(plan: routine, routineId: isStored ? routine?.id : null);
  if (context.mounted) await _open(context, ref, id);
}

/// Opens a workout and, once the lifter is back, has the run look again:
/// a workout finished meanwhile is the last one trained.
Future<void> _open(BuildContext context, WidgetRef ref, String id) async {
  await context.push(workoutRoute(id));
  if (context.mounted) ref.read(runControllerProvider).refresh();
}

/// Goes back into a free workout that is in progress.
Future<void> continueFreeWorkout(
  BuildContext context,
  WidgetRef ref,
  Workout workout,
) => _open(context, ref, workout.id);

/// Opens where one of the Workouts tab's parts lives: the program page,
/// the routines, the templates or the history.
void showPlans(BuildContext context, WidgetRef ref, PlansSegment segment) =>
    context.go(workoutsPartTarget(segment.name));

/// Stores a copy of [routine] right after the lifter's others.
Future<void> duplicateRoutine(
  BuildContext context,
  WidgetRef ref,
  Routine routine,
) async {
  final l10n = AppLocalizations.of(context);
  final ids = ref.read(editIdsProvider);
  final copy = routine.copyWith(
    id: ids(),
    name: l10n.editCopyName(l10n.routineName(routine.name)),
    slots: [
      for (final slot in routine.slots)
        Slot.fromJson({...slot.toJson(), 'id': ids()}),
    ],
  );
  await ref
      .read(routineRepositoryProvider)
      .save(copy, at: ref.read(clockProvider)());
}

/// Deletes [routine] after asking. Workouts done with it stay as they are.
Future<void> deleteRoutine(
  BuildContext context,
  WidgetRef ref,
  Routine routine,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await confirmAction(
    context,
    title: l10n.rtDeleteRoutineTitle(l10n.routineName(routine.name)),
    body: l10n.rtDeleteRoutineBody,
    confirmLabel: l10n.rtDeleteRoutine,
    isDestructive: true,
  );
  if (confirmed) await ref.read(routineRepositoryProvider).delete(routine.id);
}

/// A button as small as a pill for the one thing to do with a row.
class CompactButton extends StatelessWidget {
  const CompactButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 36),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: AppText.secondary.copyWith(fontWeight: FontWeight.w600),
      shape: const StadiumBorder(),
    ),
    child: Text(label),
  );
}
