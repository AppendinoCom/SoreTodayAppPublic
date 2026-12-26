import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/cardio_providers.dart';
import '../../data/providers.dart';
import '../../domain/cardio/cardio_log.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../domain/cardio/cardio_stats.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/cardio_text.dart';
import '../common/stats/charts.dart';
import '../common/stats/stats_widgets.dart';
import 'cardio_choice.dart';
import 'cardio_labels.dart';
import '../../domain/cardio/cardio_zone_stats.dart';
import 'zone_week_bars.dart';
import '../common/glass/glass.dart';

/// Cardio over time: time and distance per week, by kind, the pace trend,
/// best efforts and the longest sessions. Kept apart from lifted volume.
class CardioProgressScreen extends ConsumerStatefulWidget {
  const CardioProgressScreen({super.key});

  @override
  ConsumerState<CardioProgressScreen> createState() => _ProgressState();
}

class _ProgressState extends ConsumerState<CardioProgressScreen> {
  CardioModality? _modality;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activities = ref.watch(cardioActivitiesProvider);
    final now = ref.watch(clockProvider)();
    final totals = totalsByModality(activities);
    final modality = _modality ?? totals.keys.firstOrNull;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.cardioProgressTitle)),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => activities.isEmpty || modality == null
            ? Center(
                child: EmptyHint(
                  icon: Icons.directions_run_rounded,
                  title: l10n.cardioNoHistory,
                  body: l10n.cardioNoHistoryBody,
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  4,
                  16,
                  32,
                ).underBars(context),
                children: [
                  _WeeklyCharts(activities: activities, now: now),
                  SectionHeader(l10n.cardioStatsByModality),
                  CardioChoice<CardioModality>(
                    key: const Key('cardio_stats_activity'),
                    title: l10n.cardioStatsActivity,
                    values: totals.keys.toList(),
                    selected: modality,
                    labelOf: (m) => modalityLabel(l10n, m),
                    iconOf: modalityIcon,
                    onChanged: (m) => setState(() => _modality = m),
                  ),
                  const SizedBox(height: 12),
                  _ModalityStats(
                    activities: activities,
                    modality: modality,
                    total: totals[modality]!,
                  ),
                ],
              ),
      ),
    );
  }
}

class _WeeklyCharts extends ConsumerWidget {
  const _WeeklyCharts({required this.activities, required this.now});

  final List<CardioActivity> activities;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unit = ref.watch(distanceUnitProvider);
    final weeks = cardioWeeks(activities, now: now);
    final zones = zoneWeeks(activities, now: now);
    final hasZones = zones.any((w) => w.seconds.any((s) => s > 0));
    final target = onTarget(activities);
    return Column(
      children: [
        SectionHeader(l10n.cardioStatsTime),
        StatsCard(
          child: WeekBars(
            weeks: [for (final w in weeks) (w.weekStart, w.seconds / 60)],
            formatValue: (v) => l10n.cardioMinutes(v.round()),
          ),
        ),
        SectionHeader(l10n.cardioStatsDistance),
        StatsCard(
          child: WeekBars(
            weeks: [
              for (final w in weeks) (w.weekStart, unit.fromMeters(w.meters)),
            ],
            color: context.c.bl,
            formatValue: (v) =>
                formatDistance(unit.toMeters(v), unit, l10n.localeName),
          ),
        ),
        if (hasZones) ...[
          SectionHeader(l10n.cardioStatsZones),
          StatsCard(child: ZoneWeekBars(weeks: zones)),
          if (target != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.cardioStatsOnTarget((target * 100).round()),
                style: AppText.secondary.copyWith(color: context.c.mu),
              ),
            ),
        ],
      ],
    );
  }
}

class _ModalityStats extends ConsumerWidget {
  const _ModalityStats({
    required this.activities,
    required this.modality,
    required this.total,
  });

  final List<CardioActivity> activities;
  final CardioModality modality;
  final CardioTotal total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unit = ref.watch(distanceUnitProvider);
    final mine = [
      for (final a in activities)
        if (a.modality == modality) a,
    ];
    final trend = paceTrend(activities, modality);
    final best = bestEfforts(activities, modality);
    final longest = longestSessions(mine);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          [
            l10n.cardioStatsSessions(total.sessions),
            formatStopwatch(total.seconds),
            if (total.meters > 0)
              formatDistance(total.meters, unit, l10n.localeName),
          ].join(' · '),
          style: AppText.secondary.copyWith(color: context.c.mu),
        ),
        if (trend.length >= 2) ...[
          SectionHeader(l10n.cardioStatsPace),
          StatsCard(
            child: TrendChart(
              points: [for (final p in trend) (p.at, p.pace)],
              formatValue: (v) => paceText(l10n, v, modality, unit),
              formatAxis: (v) => formatStopwatch(v.round()),
            ),
          ),
        ],
        if (best.isNotEmpty) ...[
          SectionHeader(l10n.cardioStatsBest),
          _TileGrid(
            tiles: [
              for (final effort in best)
                StatTile(
                  label: _distanceName(l10n, effort.meters, unit),
                  value: formatStopwatch(effort.seconds),
                  icon: Icons.emoji_events_outlined,
                ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        _TileGrid(
          tiles: [
            if (longest.longest case final a?)
              StatTile(
                label: l10n.cardioStatsLongest,
                value: formatStopwatch(a.seconds),
                icon: Icons.timer_outlined,
              ),
            if (longest.farthest case final a?)
              StatTile(
                label: l10n.cardioStatsFarthest,
                value: formatDistance(a.meters, unit, l10n.localeName),
                icon: Icons.straighten_rounded,
              ),
          ],
        ),
      ],
    );
  }

  String _distanceName(AppLocalizations l10n, int meters, DistanceUnit unit) =>
      meters == 21097
      ? l10n.cardioHalfMarathon
      : meters < 1000
      ? l10n.unitMeters('$meters')
      : '${meters ~/ 1000} ${l10n.unitKm}';
}

class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = (constraints.maxWidth - 10) / 2;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final tile in tiles) SizedBox(width: width, child: tile),
        ],
      );
    },
  );
}
