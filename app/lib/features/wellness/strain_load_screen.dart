import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/wellness/load_rules.dart';
import '../../domain/wellness/readiness_advice.dart';
import '../../domain/wellness/strain.dart';
import '../../domain/wellness/training_load.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/glass/glass.dart';
import '../common/stats/stats_widgets.dart';
import 'load_chart.dart';
import 'load_sessions_card.dart';
import 'readiness/readiness_providers.dart';
import 'readiness/readiness_text.dart';
import 'training_load_card.dart';
import 'wellness_dial.dart';
import 'wellness_providers.dart';
import 'wellness_text.dart';

/// Strain and load (docs/WELLNESS.md §5.2, detail pages): the day's Strain
/// and where its scale comes from, the sessions with their points, the
/// training load against the usual week and the last six weeks.
class StrainLoadScreen extends ConsumerWidget {
  const StrainLoadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final day = ref.watch(wellnessShownDayProvider);
    final isToday = day == ref.watch(wellnessTodayProvider);
    final loads = ref.watch(dayLoadsProvider);
    final strain = dayStrainOf(loads, day);
    final load = trainingLoadOf(
      loads,
      day,
      logStart: ref.watch(logStartProvider),
    );
    final date = DateFormat.MMMMEEEEd(l10n.localeName).format(day.at(12, 0));
    // Loaded with the log, so the page has nothing of its own to wait for.
    ref.watch(exerciseCatalogueProvider);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        actions: [
          IconButton(
            key: const Key('strain_info'),
            tooltip: l10n.wlInfo,
            onPressed: () => _info(context),
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => ListView(
          key: const Key('strain_load_list'),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28).underBars(context),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.wlStrainLoadTitle,
                    style: AppText.screenTitle.copyWith(color: c.tx),
                  ),
                  Text(date, style: AppText.bodySm.copyWith(color: c.mu)),
                ],
              ),
            ),
            _StrainCard(
              strain: strain,
              view: ref.watch(readinessViewProvider(day)),
            ),
            _Heading(isToday ? l10n.wlSessions : date),
            LoadSessionsCard(day: day),
            _Heading(l10n.wlTrainingLoad),
            LoadRatioCard(
              load: load,
              notRecovering: ref.watch(notRecoveringProvider(day)),
            ),
            const SizedBox(height: 12),
            LoadChartCard(
              weeks: weeklyLoadsOf(loads, day),
              usual: load.ratio == null ? null : load.usual,
              ticks: [
                for (var block = loadChartWeeks - 1; block >= 0; block--)
                  block == 0
                      ? (isToday ? l10n.wlSessions : _short(l10n, day))
                      // Every other block, but not the one beside the last:
                      // its label would run into the last one's.
                      : block.isOdd && block > 1
                      ? _short(l10n, day.addDays(-7 * block - 6))
                      : null,
              ],
            ),
            const SizedBox(height: 12),
            StatsCard(
              key: const Key('strain_sets_per_muscle'),
              onTap: () => context.go(muscleVolumeRoute),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.wlSetsPerMuscle,
                      style: AppText.bodyLg.copyWith(color: c.tx),
                    ),
                  ),
                  Text(
                    l10n.wlInProgress,
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.li),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _short(AppLocalizations l10n, CalendarDay day) =>
      DateFormat.MMMd(l10n.localeName).format(day.at(12, 0));

  void _info(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.wlStrainLoadTitle),
        content: Text('${l10n.wlStrainInfo}\n\n${l10n.wlLoadInfo}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.wlDone),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
    child: Text(text, style: AppText.section.copyWith(color: context.c.tx)),
  );
}

/// The big dial, the day's load points and what the scale is.
class _StrainCard extends StatelessWidget {
  const _StrainCard({required this.strain, required this.view});

  final DayStrain strain;

  /// The day's Readiness: its band gives the target (§4.2).
  final ReadinessView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final usual = strain.usualDay;
    final reads = strain.usualDayReads;
    final target = view.target;
    return StatsCard(
      key: const Key('strain_card'),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
      child: Column(
        children: [
          WellnessDial(
            color: c.ex,
            track: c.exl,
            value: strain.shown,
            size: 200,
            target: target == null
                ? null
                : (low: target.low, high: target.high),
          ),
          const SizedBox(height: 4),
          Text(l10n.wlStrain, style: AppText.cardTitle.copyWith(color: c.ex)),
          const SizedBox(height: 14),
          Text(
            l10n.wlStrainPoints(points(strain.load.total)),
            style: AppText.bodyLg.copyWith(color: c.tx),
          ),
          if (target != null) ...[
            const SizedBox(height: 6),
            Text(
              rangeText(l10n, target),
              key: const Key('strain_target_range'),
              style: AppText.bodySm.copyWith(color: c.mu),
            ),
          ],
          if (planStrainText(l10n, view) case final plan?) ...[
            const SizedBox(height: 2),
            Text(
              plan,
              key: const Key('strain_target_plan'),
              textAlign: TextAlign.center,
              style: AppText.bodySm.copyWith(
                // Above the range in amber; under it, plain (§4.2).
                color:
                    target != null &&
                        view.plan.expectedStrain != null &&
                        target.place(view.plan.expectedStrain!) ==
                            StrainPlacement.above
                    ? c.am
                    : c.mu,
              ),
            ),
          ],
          Divider(height: 28, color: c.divider),
          Text(
            usual == null || reads == null
                ? l10n.wlScaleDefault
                : l10n.wlScaleLine(points(usual), reads),
            key: const Key('strain_scale_line'),
            textAlign: TextAlign.center,
            style: AppText.bodySm.copyWith(color: c.tx),
          ),
        ],
      ),
    );
  }
}

/// The training load with the ratio placed on its bands.
class LoadRatioCard extends StatelessWidget {
  const LoadRatioCard({
    required this.load,
    this.notRecovering = false,
    super.key,
  });

  final TrainingLoad load;

  /// Readiness stayed low through the push (§4.3).
  final bool notRecovering;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final ratio = load.ratio;
    final week = points(load.week.total);
    return StatsCard(
      key: const Key('strain_load_ratio'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LoadStatusChip(status: load.status),
              const Spacer(),
              if (ratio != null)
                Text(
                  '×${ratioText(l10n, ratio)}',
                  style: AppText.screenTitle.copyWith(color: c.tx),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            ratio == null
                ? l10n.wlLoadWeekPlain(week)
                : l10n.wlLoadAgainst(week, points(load.usual)),
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
          if (ratio != null) ...[
            const SizedBox(height: 14),
            RatioScale(ratio: ratio),
          ],
          const SizedBox(height: 12),
          Text(
            loadStatusLine(l10n, load.status, notRecovering: notRecovering),
            style: AppText.bodyLg.copyWith(color: c.tx),
          ),
        ],
      ),
    );
  }
}
