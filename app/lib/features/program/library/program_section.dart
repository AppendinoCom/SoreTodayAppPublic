import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../common/formatting.dart';
import '../../../data/providers.dart';
import '../../../domain/plan/day_range.dart';
import '../../../domain/run/day_status.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../coaching/coaching.dart';
import '../plan_text.dart';
import '../program_library_state.dart';
import '../run_state.dart';
import '../run_widgets.dart';
import '../updates/program_update_line.dart';
import 'day_pane.dart';
import 'library_parts.dart';

/// The Workouts tab's Program section: the program the lifter follows, how
/// far its cycle is and this week's days, with the way into the program
/// page; without one, what a program is and where to find one.
class ProgramSection extends ConsumerWidget {
  const ProgramSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final run = ref.watch(runStateProvider);
    // Also without one in use: programs the lifter has are only there.
    final hasPrograms =
        ref.watch(programLibraryProvider).value?.isNotEmpty ?? false;
    return LibrarySection(
      title: l10n.wkProgramTitle,
      action: hasPrograms ? l10n.wkAllPrograms : null,
      actionKey: const ValueKey('wk_all_programs'),
      onAction: () => context.push(programLibraryRoute),
      child: run.when(
        skipLoadingOnReload: true,
        data: (state) =>
            state == null ? const _Invitation() : _RunCard(state: state),
        loading: () => const SizedBox(
          height: 120,
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stackTrace) =>
            LoadFailed(onRetry: () => ref.invalidate(runStateProvider)),
      ),
    );
  }
}

/// No program followed: an invitation to browse the ready-made ones.
class _Invitation extends ConsumerWidget {
  const _Invitation();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    // With a coach who manages the plan there is nothing to pick here.
    final route = watchPlanManager(ref) == null
        ? templatesRoute
        : programLibraryRoute;
    return SurfaceCard(
      key: const ValueKey('wk_no_program'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.wkNoProgramTitle,
            style: AppText.cardTitle.copyWith(color: c.tx),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.wkNoProgramBody,
            style: AppText.secondary.copyWith(color: c.mu),
          ),
          const SizedBox(height: 14),
          FilledButton.tonal(
            key: const ValueKey('wk_browse_programs'),
            onPressed: () => context.push(route),
            child: Text(l10n.noProgramBrowse),
          ),
        ],
      ),
    );
  }
}

/// The program followed: its name, the week, the cycle's progress and the
/// days of the week the run is in.
class _RunCard extends ConsumerWidget {
  const _RunCard({required this.state});

  final RunState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final progress = state.progress;
    final week = progress.currentWeek;
    final total = progress.trainingDays.length;
    final days = [
      for (final (index, day) in state.run.program.days.indexed)
        if (!progress.plan(week, day.id).isRest) (index + 1, day.id),
    ];
    void open() => context.push(programRoute);
    return SurfaceCard(
      key: const ValueKey('wk_program_card'),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: open,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 10, 12),
              child: Row(
                children: [
                  Expanded(
                    child: _Heading(state: state, days: days.length),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.li),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: ProgressBar(
              total == 0 ? 0 : progress.completedCount / total,
            ),
          ),
          if (!progress.isCycleDone)
            for (final (number, dayId) in days)
              _DayRow(state: state, week: week, dayId: dayId, number: number),
          ProgramUpdateLine(
            state.run.program.id,
            hidesKept: true,
            padding: const EdgeInsets.fromLTRB(16, 10, 10, 14),
          ),
          Divider(height: 1, color: c.divider),
          InkWell(
            key: const ValueKey('wk_open_program'),
            onTap: open,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.wkOpenProgram,
                      style: AppText.cardTitleSm.copyWith(
                        color: c.acd,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.li),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.state, required this.days});

  final RunState state;

  /// Training days of the week the run is in.
  final int days;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final run = state.run;
    final progress = state.progress;
    final unit = planUnitOf(run.program);
    final line = [
      if (progress.isCycleDone)
        l10n.wkCycleDone(unit)
      else if (run.program.weeks.isNotEmpty)
        l10n.wkWeekOf(unit, progress.currentWeek, run.weekCount),
      // A cycle of ten days has eight of them, yet no week has eight.
      if (cycleDaysOf(run.program) == null)
        l10n.wkDaysAWeek(days)
      else
        daysPerWeekText(l10n, daysPerWeekOf(run.program)),
      if (run.startsOn case final day?)
        l10n.programStartsOn(formatDay(day, l10n.localeName))
      else if (run.isPaused)
        l10n.programPaused,
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.plan(run.program.name),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppText.section.copyWith(color: c.tx),
        ),
        const SizedBox(height: 2),
        Text(line, style: AppText.secondary.copyWith(color: c.mu)),
      ],
    );
  }
}

/// A day of this week: where it stands, its name and, on the right, the
/// day it was done (`Today`, `Tue`) or that it is up next.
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
    final status = state.progress.statusOf(week, dayId);
    final note = _note(l10n, ref.watch(clockProvider)(), status);
    final isAccent = note.$2;
    final pane = DayPaneScope.maybeOf(context);
    final day = (week: week, dayId: dayId);
    final isShown = pane?.shown == day;
    final row = InkWell(
      onTap: pane == null
          ? () => context.push(programDayRoute(week, dayId))
          : () => pane.onPick(day),
      borderRadius: pane == null ? null : _shownRadius,
      child: Padding(
        padding: pane == null
            ? const EdgeInsets.fromLTRB(16, 8, 16, 8)
            : const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children: [
            StatusDot(status, label: '$number'),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                state.progress.plan(week, dayId).name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.cardTitleSm.copyWith(color: c.tx),
              ),
            ),
            if (note.$1 case final text?)
              Text(
                text,
                style: AppText.secondary.copyWith(
                  color: isAccent ? c.acd : c.mu,
                  fontWeight: isAccent ? FontWeight.w600 : null,
                ),
              ),
          ],
        ),
      ),
    );
    if (pane == null) return row;
    return Semantics(
      selected: isShown,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isShown ? c.acl : null,
            borderRadius: _shownRadius,
          ),
          child: row,
        ),
      ),
    );
  }

  static final _shownRadius = BorderRadius.circular(AppRadii.option);

  /// What the right of the row says, and whether in the accent colour.
  (String?, bool) _note(AppLocalizations l10n, DateTime now, DayStatus status) {
    final workout = state.progress.workoutAt(week, dayId);
    return switch (status) {
      DayStatus.upNext => (l10n.wkDayUpNext, true),
      DayStatus.inProgress => (l10n.daCaptionInProgress, true),
      DayStatus.done when workout != null => _doneOn(
        l10n,
        now,
        workout.completedAt ?? workout.startedAt,
      ),
      _ => (null, false),
    };
  }

  static (String, bool) _doneOn(
    AppLocalizations l10n,
    DateTime now,
    DateTime at,
  ) {
    final isToday =
        at.year == now.year && at.month == now.month && at.day == now.day;
    return isToday
        ? (l10n.wkDayToday, true)
        : (DateFormat.E(l10n.localeName).format(at), false);
  }
}
