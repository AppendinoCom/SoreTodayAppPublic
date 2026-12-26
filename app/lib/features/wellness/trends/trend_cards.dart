import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/body_weight_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/wellness/wellness_trends.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../body_weight/body_weight.dart';
import '../../common/stats/stats_widgets.dart';
import '../biomarkers/marker_chart.dart';
import '../wellness_providers.dart';
import 'trend_providers.dart';
import 'trend_text.dart';
import '../../common/shrink_text.dart';

/// A card of the trends: a title with a note and the chevron, the number
/// under it, then the chart. A tap opens the detail page.
class TrendCard extends StatelessWidget {
  const TrendCard({
    required this.title,
    required this.onTap,
    required this.child,
    this.note,
    this.number,
    this.numberNote,
    super.key,
  });

  final String title;
  final String? note;
  final String? number;
  final String? numberNote;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final note = this.note;
    final number = this.number;
    return StatsCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(title, style: AppText.cardTitle.copyWith(color: c.tx)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  note ?? '',
                  textAlign: TextAlign.end,
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
              ),
              if (onTap != null)
                Icon(Icons.chevron_right_rounded, color: c.li)
              else
                const SizedBox(width: 6),
            ],
          ),
          if (number != null)
            Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 6),
              child: Text.rich(
                TextSpan(
                  text: number,
                  style: AppText.section.copyWith(
                    color: c.tx,
                    fontSize: 22,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  children: [
                    if (numberNote != null)
                      TextSpan(
                        text: '  $numberNote',
                        style: AppText.secondary.copyWith(color: c.mu),
                      ),
                  ],
                ),
              ),
            ),
          Padding(padding: const EdgeInsets.only(right: 6), child: child),
        ],
      ),
    );
  }
}

/// Readiness or the Sleep score over the range: the line with its normal
/// band, the range's average, and with one day so far the number alone.
class ScoreTrendCard extends ConsumerWidget {
  const ScoreTrendCard({
    required this.title,
    required this.trend,
    required this.color,
    required this.onTap,
    super.key,
  });

  final String title;
  final DayTrend trend;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final stats = trend.stats;
    return TrendCard(
      title: title,
      note: trendNote(l10n, trend),
      number: stats?.average.round().toString(),
      numberNote: stats == null
          ? null
          : trendAverageName(l10n, ref.watch(trendSpanProvider)),
      onTap: onTap,
      child: trend.hasLine
          ? MarkerChart(
              trend: trend,
              color: color,
              height: 132,
              label: (v) => v.round().toString(),
              semantics: title,
            )
          : const SizedBox.shrink(),
    );
  }
}

/// Strain over the range, a bar a day with training (a bar a week on the
/// long ranges), and the number of active days.
class StrainTrendCard extends StatelessWidget {
  const StrainTrendCard({required this.trend, required this.onTap, super.key});

  final DayTrend trend;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return TrendCard(
      key: const Key('wellness_trend_strain'),
      title: l10n.wlStrain,
      note: l10n.wtrActiveDays(trend.days),
      onTap: onTap,
      child: trend.points.isEmpty
          ? const SizedBox.shrink()
          : MarkerChart(
              trend: trend,
              color: c.ex,
              bars: true,
              compact: true,
              height: 72,
              label: (v) => v.round().toString(),
              semantics: l10n.wlStrain,
            ),
    );
  }
}

/// Soreness, rested and stress: each answer's average over the range and
/// its line (part 4, 4).
class CheckInTrendCard extends ConsumerWidget {
  const CheckInTrendCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final trends = ref.watch(checkInTrendsProvider);
    return StatsCard(
      key: const Key('wellness_trend_check_in'),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Column(
        children: [
          _AnswerRow(
            label: l10n.ciSoreness,
            trend: trends.soreness,
            color: c.am,
          ),
          Divider(height: 1, color: c.divider),
          _AnswerRow(label: l10n.ciRested, trend: trends.rested, color: c.ac),
          Divider(height: 1, color: c.divider),
          _AnswerRow(label: l10n.ciStress, trend: trends.stress, color: c.ex),
        ],
      ),
    );
  }
}

class _AnswerRow extends StatelessWidget {
  const _AnswerRow({
    required this.label,
    required this.trend,
    required this.color,
  });

  final String label;
  final DayTrend trend;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final average = trend.stats?.average;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 84,
            child: ShrinkText(
              label,
              style: AppText.bodySm.copyWith(color: c.tx),
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              average == null ? '–' : answerAverage(l10n, average),
              style: AppText.bodySm.copyWith(
                color: c.tx,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: trend.hasLine
                ? MarkerChart(
                    trend: trend,
                    color: color,
                    compact: true,
                    height: 30,
                    label: (v) => answerAverage(l10n, v),
                    semantics: label,
                  )
                : const SizedBox(height: 30),
          ),
        ],
      ),
    );
  }
}

/// Body (part 4, 6): body weight with its line over the range; a tap
/// opens Body weight with measurements and photos.
class BodyTrendCard extends ConsumerWidget {
  const BodyTrendCard({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final weighIns = ref.watch(weighInsProvider).value ?? const [];
    final trend = dayTrendOf(
      {for (final w in weighIns) w.day: w.kilograms},
      ref.watch(wellnessTodayProvider),
      ref.watch(trendSpanProvider),
    );
    final latest = weighIns.isEmpty ? null : weighIns.last.kilograms;
    return TrendCard(
      key: const Key('wellness_trend_body'),
      title: l10n.wlBodyWeight,
      note: l10n.wtrBodyNote,
      number: latest == null
          ? null
          : bodyWeightLabel(l10n, prefs.weightUnit, latest),
      numberNote: latest == null ? null : l10n.wtrLatest,
      onTap: onTap,
      child: latest == null
          ? Text(
              l10n.wtNoWeight,
              style: AppText.secondary.copyWith(color: context.c.mu),
            )
          : trend.hasLine
          ? MarkerChart(
              trend: trend,
              color: context.c.acd,
              compact: true,
              height: 48,
              label: (v) => answerAverage(l10n, v),
              semantics: l10n.wlBodyWeight,
            )
          : const SizedBox.shrink(),
    );
  }
}
