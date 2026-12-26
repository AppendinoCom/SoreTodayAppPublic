import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/stats/training_sets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/sentence_case.dart';
import '../workout/cardio/cardio_plan_text.dart';
import '../common/week_kind_widgets.dart';
import '../common/cardio_text.dart';
import '../common/stats/stats_format.dart';
import '../common/stats/stats_widgets.dart';
import 'history_model.dart';

/// One past workout in a list: the day, its name and place in the program,
/// how long, how many sets, how much volume, and its records.
class HistoryWorkoutCard extends ConsumerWidget {
  const HistoryWorkoutCard({
    required this.entry,
    required this.unit,
    super.key,
  });

  final HistoryEntry entry;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final workout = entry.workout;
    final meters = entry.cardio.meters;
    final totals = entry.totals;
    final position = workout.position;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: StatsCard(
        onTap: () => context.push(historyWorkoutRoute(workout.id)),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DateBlock(workout.startedAt),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          switch (entry.dayName) {
                            final name? => l10n.routineName(name),
                            null =>
                              entry.workout.isFree
                                  ? l10n.rtFreeWorkout
                                  : l10n.freeWorkout,
                          },
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.cardTitle.copyWith(color: c.tx),
                        ),
                      ),
                      if (entry.weekKind.isEasy) ...[
                        WeekKindBadge(entry.weekKind),
                        const SizedBox(width: 6),
                      ],
                      if (entry.recordCount > 0)
                        InfoPill(
                          '${entry.recordCount}',
                          icon: Icons.emoji_events_rounded,
                          color: c.am,
                          tint: c.aml,
                        ),
                    ],
                  ),
                  if (position != null || workout.completedAt == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        [
                          if (position != null) positionLabel(l10n, position),
                          if (workout.completedAt == null) l10n.histUnfinished,
                        ].join(' · '),
                        style: AppText.caption.copyWith(color: c.acd),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 14,
                    runSpacing: 4,
                    children: [
                      if (totals.duration case final duration?)
                        _Fact(
                          Icons.schedule_rounded,
                          // A cardio session's time reads as its clock did.
                          entry.isCardioOnly
                              ? formatStopwatch(duration.inSeconds)
                              : formatDuration(l10n, duration),
                        ),
                      if (entry.cardioDone case final done?
                          when entry.isCardioOnly)
                        _Fact(
                          Icons.format_list_numbered_rounded,
                          cardioDoneText(l10n, done),
                        )
                      else if (!entry.isCardioOnly)
                        _Fact(
                          Icons.format_list_numbered_rounded,
                          _setsLine(l10n, totals),
                        ),
                      if (totals.volume > 0)
                        _Fact(
                          Icons.fitness_center_rounded,
                          formatVolume(totals.volume, unit, l10n.localeName),
                        ),
                      if (meters > 0)
                        _Fact(
                          Icons.directions_run_rounded,
                          formatDistance(
                            meters,
                            ref.watch(distanceUnitProvider),
                            l10n.localeName,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Weekday over day of the month.
class _DateBlock extends StatelessWidget {
  const _DateBlock(this.moment);

  final DateTime moment;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final local = moment.toLocal();
    return Container(
      width: 46,
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        color: c.acl,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Column(
        children: [
          Text(
            DateFormat.E(locale).format(local).upperIn(context),
            maxLines: 1,
            style: AppText.eyebrow.copyWith(color: c.acd, fontSize: 10),
          ),
          Text(
            '${local.day}',
            style: AppText.section.copyWith(color: c.acd, fontSize: 19),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: c.li),
        const SizedBox(width: 4),
        Text(
          text,
          style: AppText.secondary.copyWith(
            color: c.mu,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// `3 sets`; a workout of warm-ups alone says so instead of `0 sets`.
String _setsLine(AppLocalizations l10n, WorkoutTotals totals) =>
    totals.sets == 0 && totals.warmupSets > 0
    ? l10n.warmupCount(totals.warmupSets)
    : l10n.setCount(totals.sets);
