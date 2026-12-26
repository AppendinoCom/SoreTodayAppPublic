import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/biomarker_tile.dart';
import '../../../domain/wellness/biomarker_trend.dart';
import '../../../domain/wellness/biomarkers.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/glass/glass.dart';
import '../../common/stats/stats_widgets.dart';
import '../wellness_providers.dart';
import 'biomarker_providers.dart';
import 'biomarker_text.dart';
import 'marker_chart.dart';

/// The trend page of one marker (docs/WELLNESS.md part 8, board B2, B3):
/// 7 days, 30 days, 90 days or 6 months up to the day the Wellness tab
/// shows; the summary, the chart with the normal band, the 7-day average
/// against the normal, and what the number is.
class MarkerScreen extends ConsumerStatefulWidget {
  const MarkerScreen({required this.marker, super.key});

  final Biomarker marker;

  @override
  ConsumerState<MarkerScreen> createState() => _MarkerScreenState();
}

class _MarkerScreenState extends ConsumerState<MarkerScreen> {
  var _span = TrendSpan.month;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final marker = widget.marker;
    final day = ref.watch(wellnessShownDayProvider);
    final trend = ref.watch(markerTrendProvider((marker, day, _span)));
    final tile = ref.watch(biomarkerTileProvider((marker, day)));
    final latest = trend.latest;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: const GlassAppBar(),
      body: Builder(
        builder: (context) => ListView(
          key: const Key('marker_list'),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28).underBars(context),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    markerTitle(l10n, latest, marker),
                    style: AppText.screenTitle.copyWith(color: c.tx),
                  ),
                  Text(
                    markerSubtitle(l10n, marker, latest),
                    key: const Key('marker_subtitle'),
                    style: AppText.bodySm.copyWith(color: c.mu),
                  ),
                ],
              ),
            ),
            SegmentedPicker<TrendSpan>(
              key: const Key('marker_spans'),
              values: TrendSpan.values,
              selected: _span,
              labelOf: (span) => _spanName(l10n, span),
              onChanged: (span) => setState(() => _span = span),
            ),
            const SizedBox(height: 12),
            _TrendCard(trend: trend),
            if (tile != null && tile.average != null) ...[
              const SizedBox(height: 12),
              _AverageCard(tile: tile),
            ],
            const SizedBox(height: 12),
            StatsCard(
              key: const Key('marker_about'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline_rounded, size: 18, color: c.mu),
                      const SizedBox(width: 6),
                      Text(
                        l10n.bmAboutTitle,
                        style: AppText.cardTitle.copyWith(color: c.tx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    markerAbout(l10n, marker),
                    style: AppText.bodySm.copyWith(color: c.mu),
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

String _spanName(AppLocalizations l10n, TrendSpan span) => switch (span) {
  TrendSpan.week => l10n.bmSpanDays(7),
  TrendSpan.month => l10n.bmSpanDays(30),
  TrendSpan.quarter => l10n.bmSpanDays(90),
  TrendSpan.halfYear => l10n.bmSpanMonths(6),
};

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.trend});

  final MarkerTrend trend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final stats = trend.stats;
    if (stats == null) {
      return StatsCard(
        key: const Key('marker_empty'),
        child: Text(
          l10n.bmNoValues,
          style: AppText.bodySm.copyWith(color: c.mu),
        ),
      );
    }
    final kind = trend.latest?.kind;
    String number(double v) => markerNumber(l10n, trend.marker, v, kind);
    final short = DateFormat.MMMd(l10n.localeName);
    final hasBand = trend.points.any((p) => p.range != null);
    return StatsCard(
      key: const Key('marker_trend'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final (i, (name, value)) in [
                (l10n.bmLatest, number(stats.latest)),
                (l10n.bmAverage, number(stats.average)),
                (l10n.bmLowest, number(stats.lowest)),
                (l10n.bmHighest, number(stats.highest)),
                (l10n.bmDays, '${stats.days}'),
              ].indexed) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: _Cell(name: name, value: value),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          MarkerChart(
            trend: trend,
            label: number,
            semantics: l10n.bmChartLabel(
              stats.days,
              number(stats.average),
              number(stats.lowest),
              number(stats.highest),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 34),
            child: Row(
              children: [
                Text(
                  short.format(trend.from.at(12, 0)),
                  style: AppText.caption.copyWith(color: c.mu),
                ),
                const Spacer(),
                Text(
                  short.format(trend.to.at(12, 0)),
                  style: AppText.caption.copyWith(color: c.mu),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (trend.span.weekly) _Legend(color: c.ac, text: l10n.bmLegendWeek),
          if (hasBand)
            _Legend(
              color: c.ac.withValues(alpha: 0.3),
              text: trend.marker == Biomarker.timeAsleep
                  ? l10n.bmLegendNeeded
                  : l10n.bmLegendNormal,
            ),
          if (hasBand) _Legend(color: c.am, text: l10n.bmLegendWorse),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.name, required this.value});

  final String name;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: c.seg,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Column(
        children: [
          FittedBox(
            child: Text(value, style: AppText.cardTitle.copyWith(color: c.tx)),
          ),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption.copyWith(color: c.mu),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
            child: const SizedBox(width: 10, height: 10),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppText.secondary.copyWith(color: context.c.mu),
          ),
        ),
      ],
    ),
  );
}

/// The 7-day average and where it stands against the normal.
class _AverageCard extends StatelessWidget {
  const _AverageCard({required this.tile});

  final BiomarkerTile tile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final marker = tile.marker;
    final average = tile.average!;
    final range = tile.range;
    final mark = markOf(marker, average, range);
    final chip = range == null
        ? null
        : switch (mark) {
            null when marker == Biomarker.timeAsleep => l10n.bmEnoughSleep,
            null => l10n.bmInRange,
            _ when marker == Biomarker.timeAsleep => l10n.bmShortOfSleep,
            _ => average < range.low ? l10n.bmBelowNormal : l10n.bmAboveNormal,
          };
    final worse = mark == MarkerMark.worse;
    return StatsCard(
      key: const Key('marker_average'),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.bmSevenDayAverage(
                markerAmount(l10n, marker, average, kind: tile.latest.kind),
              ),
              style: AppText.bodySm.copyWith(color: c.tx),
            ),
          ),
          if (chip != null)
            InfoPill(
              chip,
              key: const Key('marker_average_chip'),
              color: worse ? c.am : c.acd,
              tint: worse ? c.aml : c.acl,
            ),
        ],
      ),
    );
  }
}
