import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/stats_widgets.dart';
import '../common/glass/glass.dart';
import '../common/tab_header.dart';
import '../history/history_log_view.dart';
import 'goal_card.dart';
import 'overview/overview_view.dart';
import 'progress_providers.dart';
import 'progress_text.dart';

/// What the Progress tab shows below its header.
enum ProgressView { overview, history }

/// The Progress tab: the goal it follows in the header, then the overview
/// (a summary for the goal, the groups, more) or the history of
/// workouts. [view] comes from the route, so links can open History.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({this.view = ProgressView.overview, super.key});

  final ProgressView view;

  @override
  Widget build(BuildContext context) => TabScaffold.pinned(
    header: _Header(view: view),
    body: switch (view) {
      ProgressView.overview => const ProgressOverview(),
      ProgressView.history => const HistoryLogView(),
    },
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.view});

  final ProgressView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TabHeader(
          title: l10n.tabProgress,
          actions: [
            if (view == ProgressView.history) const _CalendarToggle(),
            const _GoalPill(),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: SegmentedPicker<ProgressView>(
            key: const Key('progress_view'),
            values: ProgressView.values,
            selected: view,
            onChanged: (picked) => context.go(progressViewRoute(picked.name)),
            labelOf: (value) => switch (value) {
              ProgressView.overview => l10n.pvOverview,
              ProgressView.history => l10n.pvHistory,
            },
          ),
        ),
      ],
    );
  }
}

/// The lifter's goal; a tap opens the goal sheet (the same one Profile
/// has).
class _GoalPill extends ConsumerWidget {
  const _GoalPill();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final goal = ref.watch(progressGoalProvider);
    return Material(
      color: c.card,
      shape: StadiumBorder(side: BorderSide(color: c.bd)),
      child: InkWell(
        key: const Key('progress_goal_pill'),
        customBorder: const StadiumBorder(),
        onTap: () => pickProgressGoal(context, ref, goal),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.flag_outlined, size: 18, color: c.ac),
              const SizedBox(width: 6),
              Text(
                goal == null ? l10n.pgGoalNone : goalName(l10n, goal),
                style: AppText.secondary.copyWith(
                  color: c.tx,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(Icons.expand_more_rounded, size: 18, color: c.mu),
            ],
          ),
        ),
      ),
    );
  }
}

/// Switches History between the list of workouts and the calendar.
class _CalendarToggle extends ConsumerWidget {
  const _CalendarToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final calendar = ref.watch(historyCalendarProvider);
    return IconButton(
      key: const ValueKey('history_calendar_toggle'),
      tooltip: calendar ? l10n.histViewWorkouts : l10n.histViewCalendar,
      onPressed: ref.read(historyCalendarProvider.notifier).toggle,
      icon: Icon(
        calendar ? Icons.view_agenda_outlined : Icons.calendar_month_outlined,
      ),
    );
  }
}
