import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/model/workout_time.dart';
import '../../domain/workout_sheet.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/sentence_case.dart';
import 'cardio/cardio_plan_text.dart';
import 'cardio/workout_clock.dart';
import 'workout_changes.dart';
import 'workout_controller.dart';
import 'workout_finished_bar.dart';
import 'workout_leave.dart';
import 'workout_text.dart';

/// What can be done to the list of exercises below it: add one, and put
/// them in another order.
class WorkoutListActions extends ConsumerWidget {
  const WorkoutListActions({
    required this.workoutId,
    required this.view,
    super.key,
  });

  final String workoutId;
  final WorkoutView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final add = OutlinedButton.icon(
      onPressed: () => addExerciseToWorkout(context, ref, workoutId),
      icon: const Icon(Icons.add_rounded, size: 20),
      label: Text(l10n.editAddExercise, overflow: TextOverflow.ellipsis),
    );
    if (!canReorderWorkout(view)) return add;
    return Row(
      children: [
        Expanded(child: add),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => showReorderSheet(context, workoutId: workoutId),
            icon: const Icon(Icons.swap_vert_rounded, size: 20),
            label: Text(l10n.rtReorder, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
    );
  }
}

/// A free workout with nothing in it yet: what it is and how to begin.
class EmptyWorkout extends ConsumerWidget {
  const EmptyWorkout({required this.workoutId, super.key});

  final String workoutId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: c.acl, shape: BoxShape.circle),
              child: Icon(Icons.fitness_center_rounded, color: c.acd, size: 28),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.rtEmptyWorkoutTitle,
            textAlign: TextAlign.center,
            style: AppText.section.copyWith(color: c.tx),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.rtEmptyWorkoutBody,
            textAlign: TextAlign.center,
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => addExerciseToWorkout(context, ref, workoutId),
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(l10n.editAddExercise),
          ),
        ],
      ),
    );
  }
}

/// How far the workout has come: sets done of all, and the time on it. In
/// a line of its own above the exercises, or [isStacked] at the end of a
/// header.
class WorkoutProgressLine extends ConsumerWidget {
  const WorkoutProgressLine({
    required this.view,
    this.isStacked = false,
    super.key,
  });

  final WorkoutView view;
  final bool isStacked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final style = AppText.counter.copyWith(color: context.c.mu);
    final progress = view.progress;
    final workout = view.workout;
    final until = workout.completedAt ?? ref.watch(clockProvider)();
    // Stands still while the workout is paused.
    final time = activeTime(workout, until);
    final done = Text(
      [
        if (progress.totalSets > 0 || progress.cardio == null)
          l10n.workoutProgress(progress.doneSets, progress.totalSets),
        if (progress.showsWarmups) l10n.warmupCount(progress.doneWarmups),
        if (progress.cardio case final cardio?) cardioDoneText(l10n, cardio),
      ].join(' · '),
      key: const Key('workout_progress_line'),
      style: style,
    );
    final spent = progress.totalSets == 0 && progress.cardio != null
        // A cardio session's time runs as a clock, as its summary and
        // history show it.
        ? WorkoutClock(workout: workout, style: style)
        : !time.isNegative && time.inHours < 12
        ? Text(formatWorkoutTime(l10n, time), style: style)
        : null;
    if (isStacked) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [done, ?spent],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          Expanded(child: done),
          ?spent,
        ],
      ),
    );
  }
}

/// The exercises of a superset, held together: done in turns, with one
/// rest after each round.
class SupersetFrame extends StatelessWidget {
  const SupersetFrame({
    required this.sheets,
    required this.children,
    super.key,
  });

  final List<ExerciseSheet> sheets;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final rest = sheets
        .map((sheet) => sheet.slot?.supersetRestSeconds ?? 0)
        .fold(0, (longest, seconds) => seconds > longest ? seconds : longest);
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 10, 6, 6),
      decoration: BoxDecoration(
        color: c.pu.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadii.card + 6),
        border: Border.all(color: c.pu.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
            child: Row(
              children: [
                Icon(Icons.repeat_rounded, size: 16, color: c.pu),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    (rest > 0
                            ? l10n.supersetWithRest(formatRest(l10n, rest))
                            : l10n.supersetGroupLabel)
                        .upperIn(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.eyebrow.copyWith(color: c.pu),
                  ),
                ),
              ],
            ),
          ),
          for (final (index, child) in children.indexed) ...[
            if (index > 0) const SizedBox(height: 6),
            child,
          ],
        ],
      ),
    );
  }
}

/// The way out of a workout: finish it, or, once finished, look at what it
/// came to and open it again.
class WorkoutFinish extends ConsumerWidget {
  const WorkoutFinish({required this.workoutId, required this.view, super.key});

  final String workoutId;
  final WorkoutView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (!view.isFinished) {
      return FilledButton(
        onPressed: () => showWorkoutSummary(
          context,
          ref,
          workoutId: workoutId,
          view: view,
          isFinishing: true,
        ),
        child: Text(l10n.finishWorkout),
      );
    }
    return WorkoutFinishedBar(
      workoutId: workoutId,
      view: view,
      onSummary: () => showWorkoutSummary(
        context,
        ref,
        workoutId: workoutId,
        view: view,
        isFinishing: false,
      ),
    );
  }
}
