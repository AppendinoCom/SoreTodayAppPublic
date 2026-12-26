import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/choices/action_sheet.dart';
import '../common/formatting.dart';
import '../program/program.dart' show planUnitOf;
import 'devices/devices_button.dart';
import 'live_records.dart';
import 'rest/rest_timer_view.dart';
import 'tips/readiness_banner.dart';
import 'workout_body.dart';
import 'workout_body_parts.dart';
import 'workout_changes.dart';
import 'workout_controller.dart';
import 'workout_leave.dart';
import 'workout_widgets.dart';
import '../common/glass/glass.dart';
import '../common/layout/window_shape.dart';
import '../common/effort_shown.dart';

/// A workout in progress or looked back at: its exercises as cards of which
/// one is open, the rest timer, and the way to finish or start over.
class WorkoutScreen extends ConsumerWidget {
  const WorkoutScreen({required this.workoutId, super.key});

  final String workoutId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workout = ref.watch(workoutProvider(workoutId));
    return LeaveWorkoutGuard(
      workoutId: workoutId,
      child: LiveRecordBanner(
        workoutId: workoutId,
        child: GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: _page(context, workout),
        ),
      ),
    );
  }

  Widget _page(BuildContext context, AsyncValue<WorkoutView> workout) {
    final l10n = AppLocalizations.of(context);
    final view = workout.value;
    final hasRail = SideRail.of(context) != null;
    final shape = WindowShape.of(context);
    // Two panes beside a rail need no bar above them: the left one starts
    // with the title, the right one with the exercise.
    final inPane =
        hasRail && shape == WindowShape.wide && (view?.sheets ?? []).isNotEmpty;
    // A header with room to spare says how far the workout has come.
    final progressInHeader = hasRail || shape != WindowShape.narrow;
    final actions = [
      const RestTimerMini(),
      if (view != null && !view.isFinished) ...[
        DevicesButton(workoutId: workoutId, startedAt: view.workout.startedAt),
        _Menu(workoutId: workoutId, view: view),
      ] else
        const SizedBox(width: 8),
    ];
    return PageScaffold(
      extendBodyBehindAppBar: true,
      // The rest is narrower than a wide window: beside it the exercises go
      // on. Not behind the keyboard, where a field must stay in sight.
      extendBody:
          shape != WindowShape.narrow &&
          MediaQuery.viewInsetsOf(context).bottom == 0,
      appBar: inPane
          ? null
          : GlassAppBar(
              title: view == null ? null : _Title(view: view),
              trailing: view == null || !progressInHeader
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: WorkoutProgressLine(view: view, isStacked: true),
                    ),
              actions: actions,
              bottom: view == null
                  ? null
                  : PreferredSize(
                      preferredSize: const Size.fromHeight(3),
                      child: _ProgressBar(view: view),
                    ),
            ),
      railButtons: inPane ? [?wayBackOf(context), ...actions] : const [],
      body: workout.when(
        skipLoadingOnReload: true,
        skipError: true,
        // A workout that does not track effort shows none, also what
        // was logged with one before.
        data: (view) => EffortShown(
          isShown: view.tracksEffort,
          child: WorkoutBody(
            workoutId: workoutId,
            view: view,
            showsProgress: !progressInHeader,
            header: inPane ? _PaneHeader(view: view) : null,
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _Failed(
          message: error is WorkoutNotFound
              ? l10n.workoutGone
              : l10n.loadFailed,
        ),
      ),
      bottomNavigationBar: const RestTimerBar(),
    );
  }
}

/// How far the workout has come, as a thin bar under its title.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.view});

  final WorkoutView view;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return LinearProgressIndicator(
      value: view.progress.fraction,
      minHeight: 3,
      color: view.isFinished ? c.gr : c.ac,
      backgroundColor: c.seg,
    );
  }
}

/// The workout's header at the top of the left pane.
class _PaneHeader extends StatelessWidget {
  const _PaneHeader({required this.view});

  final WorkoutView view;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
          child: Row(
            children: [
              Expanded(
                child: DefaultTextStyle.merge(
                  style: Theme.of(context).appBarTheme.titleTextStyle,
                  child: _Title(view: view),
                ),
              ),
              const SizedBox(width: 12),
              WorkoutProgressLine(view: view, isStacked: true),
            ],
          ),
        ),
        _ProgressBar(view: view),
      ],
    ),
  );
}

class _Title extends StatelessWidget {
  const _Title({required this.view});

  final WorkoutView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final week = view.weekNumber;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          easedWorkoutTitle(l10n, view.cardioEase) ??
              l10n.routineName(
                view.name ??
                    (view.isFree ? l10n.rtFreeWorkout : l10n.freeWorkout),
              ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          [
            if (week != null) l10n.planWeek(planUnitOf(view.program), week),
            formatDay(view.workout.startedAt, l10n.localeName),
          ].join(' · '),
          style: AppText.caption.copyWith(color: c.mu),
        ),
      ],
    );
  }
}

enum _WorkoutAction { add, reorder, pause, resume, reset, discard }

/// What can be done with the whole workout.
class _Menu extends ConsumerWidget {
  const _Menu({required this.workoutId, required this.view});

  final String workoutId;
  final WorkoutView view;

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmAction(
      context,
      title: l10n.resetWorkoutTitle,
      body: l10n.resetWorkoutBody,
      confirmLabel: l10n.resetWorkout,
      cancelLabel: l10n.sheetCancel,
    );
    if (!confirmed) return;
    await ref.read(workoutProvider(workoutId).notifier).reset();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ActionSheetButton<_WorkoutAction>(
      key: const ValueKey('workout_menu'),
      tooltip: l10n.workoutMenu,
      color: context.c.tx,
      onSelected: (action) => switch (action) {
        _WorkoutAction.add => addExerciseToWorkout(context, ref, workoutId),
        _WorkoutAction.reorder => showReorderSheet(
          context,
          workoutId: workoutId,
        ),
        _WorkoutAction.pause =>
          ref.read(workoutProvider(workoutId).notifier).pause(),
        _WorkoutAction.resume =>
          ref.read(workoutProvider(workoutId).notifier).resume(),
        _WorkoutAction.reset => _reset(context, ref),
        _WorkoutAction.discard => discardWorkout(context, ref, workoutId),
      },
      actions: () => [
        SheetAction(
          value: _WorkoutAction.add,
          icon: Icons.add_rounded,
          label: l10n.editAddExercise,
        ),
        if (canReorderWorkout(view))
          SheetAction(
            value: _WorkoutAction.reorder,
            icon: Icons.swap_vert_rounded,
            label: l10n.rtReorderExercises,
          ),
        if (!view.isFinished)
          view.workout.isPaused
              ? SheetAction(
                  value: _WorkoutAction.resume,
                  icon: Icons.play_arrow_rounded,
                  label: l10n.workoutResumeAction,
                )
              : SheetAction(
                  value: _WorkoutAction.pause,
                  icon: Icons.pause_rounded,
                  label: l10n.workoutPause,
                ),
        SheetAction(
          value: _WorkoutAction.reset,
          icon: Icons.restart_alt_rounded,
          label: l10n.resetWorkout,
          isDestructive: true,
        ),
        if (canDiscardWorkout(view))
          SheetAction(
            value: _WorkoutAction.discard,
            icon: Icons.delete_outline_rounded,
            label: l10n.rtDiscardWorkout,
            isDestructive: true,
          ),
      ],
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.bodyLg.copyWith(color: c.mu),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.pop(),
              child: Text(MaterialLocalizations.of(context).backButtonTooltip),
            ),
          ],
        ),
      ),
    );
  }
}
