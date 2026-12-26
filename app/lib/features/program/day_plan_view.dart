import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/prefs_provider.dart';
import '../../domain/model/workout_time.dart';
import '../../domain/run/day_status.dart';
import '../../domain/run/run_rules.dart';
import '../../domain/run/week_leftover.dart';
import '../../domain/settings/app_prefs.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/formatting.dart';
import '../common/glass/glass.dart';
import 'day_detail_state.dart';
import 'day_exercise_card.dart';
import 'leftover/skip_actions.dart';
import 'plan_text.dart';
import 'run_actions.dart';
import 'run_state.dart';
import 'run_widgets.dart';

/// What the day holds: its name, where it stands, the note of the week and
/// its exercises.
class DayPlanBody extends ConsumerWidget {
  const DayPlanBody({
    required this.detail,
    this.padding = const EdgeInsets.fromLTRB(16, 0, 16, 24),
    this.eyebrow,
    super.key,
  });

  final DayDetail detail;
  final EdgeInsets padding;

  /// The week and the program above the day's name, where no header of a
  /// page says them.
  final String? eyebrow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final plan = detail.plan;
    final note = l10n.plan(
      detail.state.run.week(detail.weekNumber).note?.trim() ?? '',
    );
    return ListView(
      primary: eyebrow == null,
      padding: padding.underBars(context),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow case final text?) ...[
                Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
                const SizedBox(height: 2),
              ],
              Text(plan.name, style: AppText.detailTitle.copyWith(color: c.tx)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusPill(detail.status),
                  if (detail.state.run.isPaused)
                    TagPill(
                      l10n.programPaused,
                      icon: Icons.pause_rounded,
                      color: c.am,
                      tint: c.aml,
                    ),
                  if (!plan.isRest)
                    Text(
                      describeDay(l10n, plan),
                      style: AppText.secondary.copyWith(color: c.mu),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (detail.workout != null) ...[
          _WorkoutCard(detail: detail),
          const SizedBox(height: 12),
        ],
        if (note.isNotEmpty) ...[
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow(
                  l10n.weekNote(
                    planUnitOf(detail.state.run.program),
                    detail.weekNumber,
                  ),
                ),
                const SizedBox(height: 8),
                ExpandableText(note),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (plan.isRest)
          _RestDay(text: l10n.restDayBody)
        else
          for (final (index, slot) in plan.slots.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DayExerciseCard(
                detail: detail,
                slot: slot,
                number: index + 1,
                unit: prefs.weightUnit,
              ),
            ),
      ],
    );
  }
}

/// The day's own workout: when it was begun or finished and how much is
/// logged. A finished one opens in the history.
class _WorkoutCard extends StatelessWidget {
  const _WorkoutCard({required this.detail});

  final DayDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final workout = detail.workout!;
    final finishedAt = workout.completedAt;
    final isDone = finishedAt != null;
    final spent = finishedAt == null ? null : activeTime(workout, finishedAt);
    final isTimed = spent != null && spent.inMinutes >= 5 && spent.inHours < 5;
    return SurfaceCard(
      onTap: isDone
          ? () => context.push(historyWorkoutRoute(workout.id))
          : null,
      child: Row(
        children: [
          IconTile(
            isDone ? Icons.check_rounded : Icons.play_arrow_rounded,
            color: isDone ? c.gr : c.am,
            tint: isDone ? c.grl : c.aml,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isDone
                      ? l10n.finishedOn(formatDay(finishedAt, l10n.localeName))
                      : l10n.startedOn(
                          formatDay(workout.startedAt, l10n.localeName),
                        ),
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    l10n.setsLoggedTotal(detail.loggedSets),
                    if (isTimed) formatDuration(l10n, spent),
                    if (isDone) l10n.viewInHistory,
                  ].join(' · '),
                  style: AppText.caption.copyWith(color: c.mu),
                ),
              ],
            ),
          ),
          if (isDone) Icon(Icons.chevron_right_rounded, size: 20, color: c.li),
        ],
      ),
    );
  }
}

class _RestDay extends StatelessWidget {
  const _RestDay({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        children: [
          Icon(Icons.self_improvement_rounded, size: 44, color: c.li),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppText.bodyLg.copyWith(color: c.mu),
          ),
        ],
      ),
    );
  }
}

/// Start, continue or open the day's workout, and move "up next" here.
class DayActionBar extends ConsumerWidget {
  const DayActionBar({required this.detail, this.isBar = true, super.key});

  final DayDetail detail;

  /// A bar across the bottom of a page; in a pane the buttons stand on the
  /// page itself.
  final bool isBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final state = detail.state;
    final week = detail.weekNumber, dayId = detail.plan.id;
    final action = dayActionOf(detail.status);
    final label = switch (action) {
      DayAction.none => null,
      DayAction.start => l10n.startWorkout,
      DayAction.resume => l10n.continueWorkout,
      DayAction.open => l10n.openWorkout,
      DayAction.doAnyway => l10n.skipDoAnyway,
    };
    if (label == null) return const SizedBox.shrink();
    final position = state.run.position(week, dayId);
    final canMove =
        detail.status == DayStatus.planned &&
        canMoveUpNextTo(state.progress, week, dayId);
    final canSkipDay =
        !state.run.isPaused &&
        (detail.status == DayStatus.planned ||
            detail.status == DayStatus.upNext) &&
        canSkip(state.progress, week, dayId);
    final hasLinks = canMove || canSkipDay;
    final buttons = SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, hasLinks ? 0 : 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              key: const ValueKey('day_main_action'),
              onPressed: () => action == DayAction.doAnyway
                  ? doAnyway(context, ref, state, position)
                  : openDayWorkout(context, ref, state, week, dayId),
              child: Text(label),
            ),
            if (hasLinks)
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  if (canMove)
                    TextButton(
                      onPressed: () => ref
                          .read(runControllerProvider)
                          .moveUpNextTo(state, week, dayId),
                      child: Text(l10n.trainThisNext),
                    ),
                  if (canSkipDay)
                    TextButton(
                      key: const ValueKey('day_skip'),
                      onPressed: () =>
                          showSkipSheet(context, ref, state, position),
                      child: Text(l10n.skipButton),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
    if (!isBar) return buttons;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.bd)),
      ),
      child: buttons,
    );
  }
}

/// Opens the editor of a day of the program.
class EditDayButton extends StatelessWidget {
  const EditDayButton({
    required this.programId,
    required this.weekNumber,
    required this.dayId,
    super.key,
  });

  final String programId;
  final int weekNumber;
  final String dayId;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context).editDayTitle,
    onPressed: () => context.push(dayEditorRoute(programId, weekNumber, dayId)),
    icon: const Icon(Icons.edit_outlined),
  );
}
