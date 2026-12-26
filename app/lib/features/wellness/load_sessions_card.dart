import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/history_providers.dart';
import '../../data/providers.dart';
import '../../domain/cardio/cardio_intensity.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/wellness/load_points.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/day_advice_view.dart' show workoutName;
import '../common/stats/stats_widgets.dart';
import 'wellness_providers.dart';
import 'wellness_text.dart';

/// The day's sessions with their load points (L1): a row for the lifting
/// of each workout and one for each cardio exercise in it, then the sum.
class LoadSessionsCard extends ConsumerWidget {
  const LoadSessionsCard({required this.day, super.key});

  final CalendarDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final sessions = ref.watch(sessionLoadsProvider(day));
    final names = ref.watch(exerciseCatalogueProvider).value ?? const {};
    final programs = ref.watch(programsProvider).value ?? const {};
    if (sessions.isEmpty) {
      return StatsCard(
        key: const Key('strain_sessions'),
        child: Text(
          l10n.wlNoTraining,
          style: AppText.bodySm.copyWith(color: c.mu),
        ),
      );
    }
    final rows = <Widget>[];
    var total = 0.0;
    for (final session in sessions) {
      final at = clockText(context, session.workout.startedAt);
      if (session.lifting > 0) {
        rows.add(
          _Row(
            icon: Icons.fitness_center_rounded,
            color: c.ac,
            tint: c.acl,
            title: workoutName(l10n, programs, session.workout),
            time: at,
            detail: [
              if (session.hardSets > 0) l10n.wlHardSets(session.hardSets),
              if (session.easySets > 0) l10n.wlEasySets(session.easySets),
            ].join(' · '),
            points: points(session.lifting),
          ),
        );
      }
      for (final cardio in session.cardio) {
        rows.add(
          _Row(
            icon: Icons.favorite_border_rounded,
            color: c.bl,
            tint: c.bll,
            title: names[cardio.exerciseId]?.name ?? l10n.wlCardio,
            time: at,
            detail: _cardioDetail(l10n, cardio),
            points: points(cardio.points),
          ),
        );
      }
      total += session.total;
    }
    return StatsCard(
      key: const Key('strain_sessions'),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
      child: Column(
        children: [
          for (final row in rows) ...[
            row,
            Divider(height: 1, color: c.divider),
          ],
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.wlLoadPoints,
                    style: AppText.bodySm.copyWith(color: c.mu),
                  ),
                ),
                Text(
                  l10n.wlTotalPoints(points(total)),
                  key: const Key('strain_sessions_total'),
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _cardioDetail(AppLocalizations l10n, CardioPoints cardio) {
    final weight = NumberFormat('0.0#', l10n.localeName);
    final zones = cardio.zoneMinutes;
    if (zones != null) {
      return [
        for (var zone = 0; zone < zones.length; zone++)
          if (zones[zone].round() > 0)
            l10n.wlZoneMinutes(
              zones[zone].round(),
              zone + 1,
              weight.format(zoneWeights[zone]),
            ),
      ].join(' · ');
    }
    return l10n.wlCardioMinutes(
      cardio.minutes.round(),
      weight.format(cardio.weight ?? 1),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.color,
    required this.tint,
    required this.title,
    required this.time,
    required this.detail,
    required this.points,
  });

  final IconData icon;
  final Color color;
  final Color tint;
  final String title;
  final String time;
  final String detail;
  final int points;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$title ',
                        style: AppText.cardTitleSm.copyWith(
                          color: c.tx,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text: time,
                        style: AppText.secondary.copyWith(color: c.mu),
                      ),
                    ],
                  ),
                ),
                Text(detail, style: AppText.secondary.copyWith(color: c.mu)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text('$points', style: AppText.cardTitle.copyWith(color: c.tx)),
        ],
      ),
    );
  }
}
