import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/model/workout.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/stats/consistency.dart';
import '../../domain/stats/weekly_stats.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/formatting.dart';
import '../common/stats/charts.dart';
import '../common/stats/stats_format.dart';
import '../common/stats/stats_widgets.dart';

/// The numbers of the lifter's training: training days, days per week,
/// the week streak and the exercises trained.
class TrainingStatTiles extends StatelessWidget {
  const TrainingStatTiles({
    required this.workouts,
    required this.consistency,
    super.key,
  });

  final List<Workout> workouts;
  final Consistency consistency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final trained = {
      for (final workout in workouts)
        for (final exercise in workout.exercises) exercise.exerciseId,
    };
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatTile(
                label: l10n.histTrainingDays,
                icon: Icons.event_available_rounded,
                value: '${consistency.trainingDays}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatTile(
                label: l10n.histPerWeek,
                icon: Icons.speed_rounded,
                tint: c.bl,
                value: formatNumber(
                  (consistency.averagePerWeek * 10).round() / 10,
                  l10n.localeName,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: StatTile(
                label: l10n.histStreak,
                icon: Icons.local_fire_department_rounded,
                tint: c.am,
                value: '${consistency.weekStreak}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatTile(
                label: l10n.histExercisesTrained,
                icon: Icons.fitness_center_rounded,
                tint: c.pu,
                value: '${trained.length}',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The volume of the last twelve weeks, under its heading.
class WeeklyVolumeChart extends StatelessWidget {
  const WeeklyVolumeChart({
    required this.workouts,
    required this.now,
    required this.unit,
    required this.firstWeekday,
    super.key,
  });

  final List<Workout> workouts;
  final DateTime now;
  final WeightUnit unit;
  final int firstWeekday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final volume = weeklyVolume(workouts, now: now, firstWeekday: firstWeekday);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.histWeeklyVolume),
        _ChartCard(
          caption: l10n.histWeeklyVolumeSub,
          child: WeekBars(
            weeks: [
              for (final week in volume)
                (week.weekStart, unit.fromKg(week.value)),
            ],
            formatValue: (shown) =>
                formatVolume(unit.toKg(shown), unit, locale),
          ),
        ),
      ],
    );
  }
}

/// Training days per week of the last twelve weeks, under its heading.
class ConsistencyChart extends StatelessWidget {
  const ConsistencyChart({
    required this.workouts,
    required this.now,
    required this.firstWeekday,
    super.key,
  });

  final List<Workout> workouts;
  final DateTime now;
  final int firstWeekday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final days = weeklyTrainingDays(
      workouts,
      now: now,
      firstWeekday: firstWeekday,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.histConsistency),
        _ChartCard(
          caption: l10n.histConsistencySub,
          child: WeekBars(
            weeks: [for (final week in days) (week.weekStart, week.value)],
            maxValue: 7,
            color: context.c.bl,
            formatValue: (value) => l10n.histDays(value.round()),
          ),
        ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.caption, required this.child});

  final String caption;
  final Widget child;

  @override
  Widget build(BuildContext context) => StatsCard(
    padding: const EdgeInsets.fromLTRB(10, 14, 16, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 14),
          child: Text(
            caption,
            style: AppText.secondary.copyWith(color: context.c.mu),
          ),
        ),
        child,
      ],
    ),
  );
}
