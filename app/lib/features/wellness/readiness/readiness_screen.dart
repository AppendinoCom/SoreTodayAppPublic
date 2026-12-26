import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/readiness.dart';
import '../../../domain/wellness/sleep_day.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/glass/glass.dart';
import '../../common/stats/stats_widgets.dart';
import '../wellness_dial.dart';
import '../wellness_providers.dart';
import '../wellness_text.dart';
import 'readiness_history.dart';
import 'readiness_parts.dart';
import 'readiness_providers.dart';
import 'readiness_text.dart';
import 'readiness_warnings_card.dart';

/// The Readiness page (docs/WELLNESS.md §5.2, board R1–R4) of the day the
/// Wellness tab shows: the score, what it is built from, each part with
/// its points, value and normal range, the warnings, the last 30 days and
/// an *i*.
class ReadinessScreen extends ConsumerWidget {
  const ReadinessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final day = ref.watch(wellnessShownDayProvider);
    final view = ref.watch(readinessViewProvider(day));
    final readiness = view.readiness;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        actions: [
          IconButton(
            key: const Key('readiness_info'),
            tooltip: l10n.wlInfo,
            onPressed: () => _info(context),
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: Builder(
        builder: (context) => ListView(
          key: const Key('readiness_list'),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28).underBars(context),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.wlReadiness,
                    style: AppText.screenTitle.copyWith(color: c.tx),
                  ),
                  Text(
                    _subtitle(context, view),
                    key: const Key('readiness_subtitle'),
                    style: AppText.bodySm.copyWith(color: c.mu),
                  ),
                ],
              ),
            ),
            if (readiness == null)
              StatsCard(
                key: const Key('readiness_none'),
                child: Text(
                  l10n.rdNoScore,
                  style: AppText.bodySm.copyWith(color: c.mu),
                ),
              )
            else ...[
              _ScoreCard(view: view, readiness: readiness),
              if (readiness.bodySignalsOff) ...[
                const SizedBox(height: 12),
                _Banner(text: l10n.rdLineBodySignals),
              ],
              _Heading(l10n.rdWentIntoIt),
              ReadinessPartsCard(view: view),
              if (readiness.hasHeart && !readiness.hasHrv) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.rdNoHrvNote,
                  key: const Key('readiness_no_hrv'),
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
              ],
              _Heading(
                l10n.rdWarnings,
                trailing: readiness.warnings.total > 0
                    ? l10n.rdWarningsOff(
                        NumberFormat(
                          '0.#',
                          l10n.localeName,
                        ).format(readiness.warnings.total),
                      )
                    : null,
              ),
              ReadinessWarningsCard(warnings: readiness.warnings),
            ],
            ReadinessHistoryCard(day: day),
          ],
        ),
      ),
    );
  }

  String _subtitle(BuildContext context, ReadinessView view) {
    final l10n = AppLocalizations.of(context);
    final date = DateFormat.MMMMEEEEd(l10n.localeName)
        .format(view.day.at(12, 0));
    return switch (view.sleep.night) {
      MeasuredNight(:final sleep) => l10n.rdSubtitle(
        date,
        clockText(context, sleep.start),
        clockText(context, sleep.end),
      ),
      _ => date,
    };
  }

  Future<void> _info(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.wlReadiness),
        content: Text(l10n.rdInfo),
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

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.view, required this.readiness});

  final ReadinessView view;
  final Readiness readiness;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final (color, track) = readinessColors(c, readiness.band);
    final line = readinessLineText(l10n, view);
    return StatsCard(
      key: const Key('readiness_score'),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
      child: Column(
        children: [
          WellnessDial(
            color: color,
            track: track,
            value: readiness.score,
            size: 200,
          ),
          Text(
            readinessBandName(l10n, readiness.band),
            style: AppText.cardTitle.copyWith(color: color),
          ),
          if (readiness.learning)
            Text(
              l10n.rdLearningNormal,
              style: AppText.secondary.copyWith(color: c.mu),
            ),
          if (line != null && !readiness.bodySignalsOff) ...[
            const SizedBox(height: 12),
            Text(
              line,
              textAlign: TextAlign.center,
              style: AppText.bodySm.copyWith(color: c.tx),
            ),
          ],
          const SizedBox(height: 12),
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.divider,
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                readinessSourceText(l10n, readiness.source),
                key: const Key('readiness_source'),
                style: AppText.secondary.copyWith(
                  color: c.tx,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      key: const Key('readiness_body_signals'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.aml,
        borderRadius: BorderRadius.circular(AppRadii.cardSm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: c.am),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: AppText.bodySm.copyWith(color: c.tx)),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final trailing = this.trailing;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: AppText.section.copyWith(color: c.tx)),
          ),
          if (trailing != null)
            Text(trailing, style: AppText.secondary.copyWith(color: c.mu)),
        ],
      ),
    );
  }
}
