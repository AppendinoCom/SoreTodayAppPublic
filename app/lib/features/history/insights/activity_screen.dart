import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/stats/activity.dart';
import '../../../domain/stats/activity_year.dart';
import '../../../domain/stats/periods.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/formatting.dart';
import '../../common/stats/stats_widgets.dart';
import '../history_workout_card.dart';
import 'activity_widgets.dart';
import 'insight_providers.dart';
import '../../common/glass/glass.dart';

/// A year of training days at a time: how often, how regularly, and the
/// workouts of a day picked on the map.
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  int? _year;
  DateTime? _picked;

  void _showYear(int year) => setState(() {
    _year = year;
    _picked = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final log = ref.watch(activityLogProvider);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.actTitle)),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => log.when(
          data: (log) => _body(context, log),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(child: Text(l10n.loadFailed)),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, ActivityLog log) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final now = ref.watch(clockProvider)();
    final firstWeekday = firstWeekdayOf(context);
    final years = activityYears(log, now);
    final year = _year ?? years.first;
    final data = ref.watch(activityYearProvider((year, firstWeekday)));
    if (data == null) return const SizedBox.shrink();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32).underBars(context),
      children: [
        YearSwitcher(
          year: year,
          onOlder: year > years.last ? () => _showYear(year - 1) : null,
          onNewer: year < years.first ? () => _showYear(year + 1) : null,
        ),
        const SizedBox(height: 8),
        _tiles(
          l10n,
          data,
          isCurrent: year == now.year,
          firstWeekday: firstWeekday,
        ),
        const SizedBox(height: 14),
        StatsCard(
          key: const Key('activity_map'),
          padding: const EdgeInsets.fromLTRB(10, 14, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              YearMap(
                key: ValueKey(year),
                data: data,
                log: log,
                today: dayOf(now),
                selected: _picked,
                onDay: (day) =>
                    setState(() => _picked = day == _picked ? null : day),
              ),
              const SizedBox(height: 12),
              const ActivityLegend(),
            ],
          ),
        ),
        if (_picked case final day?)
          ..._dayWorkouts(context, log, day)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 0),
            child: Text(
              data.workouts == 0 ? l10n.actYearEmpty : l10n.actTapDay,
              style: AppText.secondary.copyWith(color: c.mu),
            ),
          ),
      ],
    );
  }

  Widget _tiles(
    AppLocalizations l10n,
    ActivityYear data, {
    required bool isCurrent,
    required int firstWeekday,
  }) {
    final c = context.c;
    final run = ref.watch(currentWeekRunProvider(firstWeekday));
    // Both tiles of a row as tall as the taller, also when only one has a
    // line under its number.
    Widget pair(Widget a, Widget b) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: a),
          const SizedBox(width: 10),
          Expanded(child: b),
        ],
      ),
    );
    return Column(
      children: [
        pair(
          StatTile(
            key: const Key('activity_workouts'),
            label: l10n.actWorkouts,
            icon: Icons.fitness_center_rounded,
            value: '${data.workouts}',
          ),
          StatTile(
            key: const Key('activity_per_week'),
            label: l10n.actPerWeek,
            icon: Icons.speed_rounded,
            tint: c.bl,
            value: formatNumber(
              (data.averagePerWeek * 10).round() / 10,
              l10n.localeName,
            ),
          ),
        ),
        const SizedBox(height: 10),
        pair(
          isCurrent
              ? StatTile(
                  key: const Key('activity_current_run'),
                  label: l10n.actCurrentRun,
                  icon: Icons.local_fire_department_rounded,
                  tint: c.am,
                  value: '$run',
                  detail: l10n.actWeeks(run),
                )
              : StatTile(
                  key: const Key('activity_days'),
                  label: l10n.histTrainingDays,
                  icon: Icons.event_available_rounded,
                  tint: c.am,
                  value: '${data.trainingDays}',
                ),
          StatTile(
            key: const Key('activity_longest_run'),
            label: l10n.actLongestRun,
            icon: Icons.emoji_events_rounded,
            tint: c.pu,
            value: '${data.longestRun}',
            detail: l10n.actWeeks(data.longestRun),
          ),
        ),
      ],
    );
  }

  List<Widget> _dayWorkouts(
    BuildContext context,
    ActivityLog log,
    DateTime day,
  ) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final byId = ref.watch(historyEntryByIdProvider);
    final activity = log.of(day);
    final title = DateFormat.MMMMEEEEd(l10n.localeName).format(day);
    return [
      SectionHeader(
        title[0].toUpperCase() + title.substring(1),
        detail: activity == null ? null : l10n.actDaySets(activity.sets),
      ),
      for (final id in activity?.workoutIds ?? const <String>[])
        if (byId[id] case final entry?)
          HistoryWorkoutCard(entry: entry, unit: prefs.weightUnit),
      if (activity == null)
        Text(
          l10n.histNoWorkoutThatDay,
          style: AppText.secondary.copyWith(color: c.mu),
        ),
    ];
  }
}
