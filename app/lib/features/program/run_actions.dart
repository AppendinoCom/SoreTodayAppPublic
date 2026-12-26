import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../domain/run/run_rules.dart';
import '../../l10n/generated/app_localizations.dart';
import 'leftover/skip_actions.dart';
import 'plan_text.dart';
import 'run_state.dart';

/// Asks before something that cannot be taken back. Returns whether the
/// lifter said yes.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  bool isDestructive = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final c = context.c;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title, style: AppText.section.copyWith(color: c.tx)),
      content: Text(body, style: AppText.bodySm.copyWith(color: c.mu)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(foregroundColor: c.mu),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(
            foregroundColor: isDestructive ? c.rd : c.ac,
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Opens the workout of a day of the run, starting it when there is none.
/// A paused program is resumed first, after asking.
Future<void> openDayWorkout(
  BuildContext context,
  WidgetRef ref,
  RunState state,
  int weekNumber,
  String dayId,
) async {
  final l10n = AppLocalizations.of(context);
  final controller = ref.read(runControllerProvider);
  final isStart = state.progress.workoutAt(weekNumber, dayId) == null;
  if (state.run.isPaused && isStart) {
    final resume = await confirmAction(
      context,
      title: l10n.resumeToTrainTitle,
      body: l10n.resumeToTrainBody,
      confirmLabel: l10n.resumeAndStart,
    );
    if (!resume) return;
    await controller.resume(state);
  }
  final workoutId = await controller.openWorkout(state, weekNumber, dayId);
  if (!context.mounted) return;
  await context.push(workoutRoute(workoutId));
  controller.refresh();
}

/// Starts the next cycle once the lifter confirms.
Future<void> confirmNextCycle(
  BuildContext context,
  WidgetRef ref,
  RunState state,
) async {
  final l10n = AppLocalizations.of(context);
  final unit = planUnitOf(state.run.program);
  final confirmed = await confirmAction(
    context,
    title: l10n.nextCycleTitle(unit, state.run.cycle + 1),
    body: l10n.nextCycleBody(unit, state.run.cycle),
    confirmLabel: l10n.nextCycleConfirm,
  );
  if (confirmed) await ref.read(runControllerProvider).startNextCycle(state);
}

/// Restarts the current cycle once the lifter confirms losing its log.
Future<void> confirmRestartCycle(
  BuildContext context,
  WidgetRef ref,
  RunState state,
) async {
  final l10n = AppLocalizations.of(context);
  final unit = planUnitOf(state.run.program);
  final restart = CycleRestart.of(state.progress);
  final confirmed = await confirmAction(
    context,
    title: l10n.restartCycleTitle(unit, restart.cycle),
    body: l10n.restartCycleBody(unit, restart.workoutCount),
    confirmLabel: l10n.restartCycleConfirm,
    isDestructive: true,
  );
  if (confirmed) await ref.read(runControllerProvider).restartCycle(state);
}

/// Leaves out the day that is up next and says which day follows, with
/// an Undo.
Future<void> skipUpNext(
  BuildContext context,
  WidgetRef ref,
  RunState state,
) async {
  final next = state.progress.next;
  if (next == null) return;
  await skipWithUndo(context, ref, state, [next], carryOnOnUndo: false);
}
