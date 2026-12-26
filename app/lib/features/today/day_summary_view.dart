import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/today/day_summary.dart';
import '../../l10n/generated/app_localizations.dart';
import '../cardio/cardio.dart' show modalityIcon;
import '../common/cardio_text.dart';
import '../common/proposal_day.dart' show importStoreName;
import '../common/sentence_case.dart';
import '../common/stats/stats_format.dart';
import 'day_summary_provider.dart';
import 'today_text.dart';

/// Today's finished sessions as a card of its own, under a day that
/// still has something planned or open: what is done, summed up, below
/// what is left to do. Nothing when nothing is finished yet.
class DaySummaryCard extends ConsumerWidget {
  const DaySummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(todaySummaryProvider);
    if (summary.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        key: const ValueKey('today_day_summary'),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: c.bd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle_rounded, size: 20, color: c.gr),
                const SizedBox(width: 8),
                Text(
                  l10n.dsDoneToday.upperIn(context),
                  style: AppText.eyebrow.copyWith(color: c.gr),
                ),
              ],
            ),
            const SizedBox(height: 4),
            DaySummaryList(summary: summary),
          ],
        ),
      ),
    );
  }
}

/// Each finished session as a row (a tap opens it), then, with more
/// than one, the day's total, then the records set.
class DaySummaryList extends ConsumerWidget {
  const DaySummaryList({required this.summary, super.key});

  final DaySummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final facts = _Facts.of(ref, l10n);
    final names = ref.watch(exerciseCatalogueProvider).value ?? const {};
    final records = summary.recordExerciseIds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final s in summary.sessions) _SessionRow(session: s, facts: facts),
        if (summary.sessions.length > 1) ...[
          Divider(height: 1, color: c.divider),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              l10n.dsTotal(facts.total(summary)),
              key: const ValueKey('today_day_total'),
              style: AppText.bodySm.copyWith(
                color: c.tx,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        if (records.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.emoji_events_rounded, size: 18, color: c.am),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.dsRecords(
                      summary.recordCount,
                      [for (final id in records) names[id]?.name ?? id]
                          .join(', '),
                    ),
                    key: const ValueKey('today_day_records'),
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// How a session and the day are put in numbers: time, sets, volume and
/// distance in the lifter's units.
class _Facts {
  const _Facts(this.l10n, this.weight, this.distance);

  factory _Facts.of(WidgetRef ref, AppLocalizations l10n) => _Facts(
    l10n,
    ref.watch(prefsProvider).value?.weightUnit ?? WeightUnit.kg,
    ref.watch(distanceUnitProvider),
  );

  final AppLocalizations l10n;
  final WeightUnit weight;
  final DistanceUnit distance;

  String _line({
    Duration? duration,
    int sets = 0,
    double volume = 0,
    num meters = 0,
  }) => [
    if (duration != null && duration > Duration.zero)
      formatDuration(l10n, duration),
    if (sets > 0) l10n.setCount(sets),
    if (volume > 0) formatVolume(volume, weight, l10n.localeName),
    if (meters > 0) formatDistance(meters, distance, l10n.localeName),
  ].join(' · ');

  /// `52 min · 16 sets · 4,200 kg`, `31 min · 5.2 km`.
  String session(SessionSummary s) => _line(
    duration: s.duration,
    sets: s.sets,
    volume: s.volumeKg,
    meters: s.meters,
  );

  /// `1 h 23 min · 16 sets · 4,200 kg · 5.2 km`: how many sessions is
  /// said above.
  String total(DaySummary d) => _line(
    duration: d.duration,
    sets: d.sets,
    volume: d.volumeKg,
    meters: d.meters,
  );
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session, required this.facts});

  final SessionSummary session;
  final _Facts facts;

  @override
  Widget build(BuildContext context) {
    final l10n = facts.l10n;
    final c = context.c;
    final s = session;
    final line = [
      facts.session(s),
      if (s.importedFrom != null) importStoreName(l10n, s.importedFrom),
    ].where((part) => part.isNotEmpty).join(' · ');
    return InkWell(
      key: ValueKey('today_day_session_${s.workoutId}'),
      onTap: () => context.push(historyWorkoutRoute(s.workoutId)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(
              s.isCardio
                  ? modalityIcon(s.modality ?? CardioModality.other)
                  : Icons.fitness_center_rounded,
              size: 22,
              color: c.ac,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sessionName(l10n, s.title),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.cardTitle.copyWith(color: c.tx),
                  ),
                  if (line.isNotEmpty)
                    Text(line, style: AppText.secondary.copyWith(color: c.mu)),
                ],
              ),
            ),
            if (s.recordCount > 0) ...[
              const SizedBox(width: 8),
              Icon(Icons.emoji_events_rounded, size: 18, color: c.am),
              Text(
                '${s.recordCount}',
                style: AppText.bodySm.copyWith(color: c.am),
              ),
            ],
            Icon(Icons.chevron_right_rounded, color: c.li),
          ],
        ),
      ),
    );
  }
}
