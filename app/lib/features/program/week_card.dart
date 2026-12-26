import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../domain/run/day_status.dart';
import '../../domain/model/workout.dart';
import '../../domain/run/week_leftover.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../coaching/coaching.dart';
import '../common/choices/action_sheet.dart';
import 'leftover/skip_actions.dart';
import 'plan_text.dart';
import 'run_state.dart';
import 'run_widgets.dart';
import 'week_kind_control.dart';

/// One week of the cycle: its block label, a mark per day and how many
/// workouts are done. Open, it lists the days it has with a way into each;
/// a day whose exercises are all in other weeks is not among them. A
/// program without weeks shows its days and nothing about weeks.
class WeekCard extends StatelessWidget {
  const WeekCard({
    required this.state,
    required this.week,
    required this.isOpen,
    required this.onToggle,
    super.key,
  });

  final RunState state;
  final int week;
  final bool isOpen;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final run = state.run;
    final isCurrent =
        !state.progress.isCycleDone && state.progress.currentWeek == week;
    final note = l10n.plan(run.week(week).note?.trim() ?? '');
    if (run.program.weeks.isEmpty) {
      return SurfaceCard(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            for (final (index, day) in run.program.days.indexed)
              _DayRow(
                state: state,
                week: week,
                dayId: day.id,
                number: index + 1,
              ),
          ],
        ),
      );
    }
    return SurfaceCard(
      padding: EdgeInsets.zero,
      borderColor: isCurrent ? c.ac.withValues(alpha: 0.45) : null,
      child: Column(
        children: [
          _WeekHeader(
            state: state,
            week: week,
            isCurrent: isCurrent,
            isOpen: isOpen,
            onTap: onToggle,
          ),
          if (isOpen) ...[
            Divider(color: c.divider),
            if (note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: ExpandableText(note, collapsedLines: 2),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: WeekKindControl(state: state, week: week),
              ),
            ),
            for (final (index, day) in run.program.days.indexed)
              if (state.progress.isInWeek(week, day.id))
                _DayRow(
                  state: state,
                  week: week,
                  dayId: day.id,
                  number: index + 1,
                ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

class _WeekHeader extends StatelessWidget {
  const _WeekHeader({
    required this.state,
    required this.week,
    required this.isCurrent,
    required this.isOpen,
    required this.onTap,
  });

  final RunState state;
  final int week;
  final bool isCurrent;
  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final progress = state.progress;
    final label = state.run.week(week).label;
    final tally = progress.weekTally(week);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          l10n.planWeek(planUnitOf(state.run.program), week),
                          style: AppText.cardTitle.copyWith(color: c.tx),
                        ),
                      ),
                      if (isCurrent) ...[
                        const SizedBox(width: 8),
                        TagPill(l10n.currentWeek, color: c.acd, tint: c.acl),
                      ],
                      if (state.run.week(week).kind.isEasy) ...[
                        const SizedBox(width: 6),
                        WeekKindBadge(state.run.week(week).kind),
                      ],
                    ],
                  ),
                  if (label != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      l10n.plan(label),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final day in state.run.program.days)
                        if (progress.isInWeek(week, day.id))
                          Padding(
                            padding: const EdgeInsets.only(right: 5),
                            child: StatusDot(
                              progress.statusOf(week, day.id),
                              size: 12,
                            ),
                          ),
                      if (tally.skipped > 0)
                        Flexible(
                          child: Text(
                            l10n.skipWeekSkipped(tally.skipped),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption.copyWith(color: c.mu),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (progress.isWeekDone(week))
              Icon(Icons.check_circle_rounded, size: 18, color: c.gr)
            else
              Text(
                l10n.workoutsOf(tally.done, tally.total),
                style: AppText.counter.copyWith(color: c.mu),
              ),
            const SizedBox(width: 4),
            Icon(
              isOpen ? Icons.expand_less_rounded : Icons.expand_more_rounded,
              color: c.li,
            ),
          ],
        ),
      ),
    );
  }
}

class _DayRow extends ConsumerWidget {
  const _DayRow({
    required this.state,
    required this.week,
    required this.dayId,
    required this.number,
  });

  final RunState state;
  final int week;
  final String dayId;
  final int number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final plan = state.progress.plan(week, dayId);
    final status = state.progress.statusOf(week, dayId);
    final isRest = status == DayStatus.rest;
    return InkWell(
      onTap: () => context.push(programDayRoute(week, dayId)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 5, 4, 5),
        child: Row(
          children: [
            StatusDot(status, label: '$number'),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.cardTitleSm.copyWith(
                      color: isRest ? c.mu : c.tx,
                    ),
                  ),
                  Text(
                    plan.isRest ? l10n.restDay : describeDay(l10n, plan),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                ],
              ),
            ),
            if (status == DayStatus.upNext ||
                status == DayStatus.inProgress ||
                status == DayStatus.skipped)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: StatusPill(status),
              ),
            if (watchPlanManager(ref) == null)
              IconButton(
                tooltip: l10n.editDayTitle,
                onPressed: () => context.push(
                  dayEditorRoute(state.run.program.id, week, dayId),
                ),
                icon: Icon(Icons.edit_outlined, size: 18, color: c.li),
              ),
            if (_skipActionsOf(status).isNotEmpty)
              _DayMenu(
                state: state,
                position: state.run.position(week, dayId),
                actions: _skipActionsOf(status),
              ),
          ],
        ),
      ),
    );
  }
}

/// What a day's menu offers on the program overview.
enum _DayMenuAction { skip, skipRest, doAnyway }

List<_DayMenuAction> _skipActionsOf(DayStatus status) => switch (status) {
  DayStatus.planned ||
  DayStatus.upNext => const [_DayMenuAction.skip, _DayMenuAction.skipRest],
  DayStatus.skipped => const [_DayMenuAction.doAnyway],
  _ => const [],
};

/// Skip a day or the rest of its week, or train a skipped one anyway.
class _DayMenu extends ConsumerWidget {
  const _DayMenu({
    required this.state,
    required this.position,
    required this.actions,
  });

  final RunState state;
  final ProgramPosition position;
  final List<_DayMenuAction> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final rest = restOfWeekFrom(state.progress, position);
    final week = position.weekNumber, dayId = position.dayId;
    final plan = state.progress.plan(week, dayId);
    return ActionSheetButton<_DayMenuAction>(
      key: ValueKey('day_menu_${week}_$dayId'),
      tooltip: l10n.editDayOptions,
      title: plan.name,
      icon: Icons.more_vert_rounded,
      color: c.li,
      actions: () => [
        for (final action in actions)
          if (action != _DayMenuAction.skipRest || rest.length > 1)
            SheetAction(
              value: action,
              icon: switch (action) {
                _DayMenuAction.doAnyway => Icons.replay_rounded,
                _ => Icons.skip_next_rounded,
              },
              label: switch (action) {
                _DayMenuAction.skip => l10n.skipThisDay,
                _DayMenuAction.skipRest => l10n.skipRestOfWeek(
                  planUnitOf(state.run.program),
                  week,
                ),
                _DayMenuAction.doAnyway => l10n.skipDoAnyway,
              },
            ),
      ],
      onSelected: (action) => switch (action) {
        _DayMenuAction.skip => skipWithUndo(context, ref, state, [
          position,
        ], carryOnOnUndo: false),
        _DayMenuAction.skipRest => skipWithUndo(
          context,
          ref,
          state,
          rest,
          carryOnOnUndo: false,
        ),
        _DayMenuAction.doAnyway => doAnyway(context, ref, state, position),
      },
    );
  }
}
