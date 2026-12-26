import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/stats/consistency.dart';
import '../../domain/stats/periods.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/stats_widgets.dart';
import 'history_model.dart';
import 'history_workout_card.dart';
import '../common/glass/glass.dart';

/// Past workouts newest first under their months, below a summary of this
/// week, this month and all time.
class HistoryWorkoutsView extends StatelessWidget {
  const HistoryWorkoutsView({
    required this.entries,
    required this.consistency,
    required this.unit,
    super.key,
  });

  final List<HistoryEntry> entries;
  final Consistency consistency;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final months = groupBy(
      entries,
      (HistoryEntry entry) => monthStartOf(entry.workout.startedAt),
    );
    // Month headings and workouts in one flat list.
    final items = <Object>[
      for (final MapEntry(key: month, value: workouts) in months.entries) ...[
        (month, workouts.length),
        ...workouts,
      ],
    ];
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            16,
            4,
            16,
            0,
          ).underBars(context).copyWith(bottom: 0),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(
                  child: StatTile(
                    label: l10n.histThisWeek,
                    value: '${consistency.thisWeek}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    label: l10n.histThisMonth,
                    value: '${consistency.thisMonth}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    label: l10n.histTotal,
                    value: '${consistency.total}',
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            16,
            0,
            16,
            24,
          ).underBottomBar(context),
          sliver: SliverList.builder(
            itemCount: items.length,
            itemBuilder: (context, index) => switch (items[index]) {
              (final DateTime month, final int count) => MonthTitle(
                month,
                detail: l10n.statWorkouts(count),
              ),
              final HistoryEntry entry => HistoryWorkoutCard(
                entry: entry,
                unit: unit,
              ),
              _ => const SizedBox.shrink(),
            },
          ),
        ),
      ],
    );
  }
}

/// `December 2026` with a count beside it.
class MonthTitle extends StatelessWidget {
  const MonthTitle(this.month, {this.detail, super.key});

  final DateTime month;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final name = DateFormat.yMMMM(locale).format(month);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              // Some locales write month names in lower case; a heading
              // starts with a capital.
              name[0].toUpperCase() + name.substring(1),
              style: AppText.section.copyWith(color: c.tx),
            ),
          ),
          if (detail != null)
            Text(detail!, style: AppText.secondary.copyWith(color: c.mu)),
        ],
      ),
    );
  }
}
