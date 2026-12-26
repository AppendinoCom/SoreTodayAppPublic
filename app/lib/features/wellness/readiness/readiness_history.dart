import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/readiness.dart';
import '../../../domain/wellness/readiness_rules.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/stats_widgets.dart';
import '../wellness_providers.dart';
import 'readiness_providers.dart';
import 'readiness_text.dart';

/// The last 30 days of Readiness (board R1): a bar a day in its band's
/// colour, the day looked at strongest, the band lines and the average.
class ReadinessHistoryCard extends ConsumerWidget {
  const ReadinessHistoryCard({required this.day, super.key});

  final CalendarDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final scores = ref.watch(readinessScoresProvider(day));
    final known = scores.nonNulls.toList();
    if (known.isEmpty) return const SizedBox.shrink();
    final average = (known.reduce((a, b) => a + b) / known.length).round();
    final isToday = day == ref.watch(wellnessTodayProvider);
    final short = DateFormat.MMMd(l10n.localeName);
    final first = day.addDays(-(ReadinessRules.historyDays - 1));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.rdLast30,
                  style: AppText.section.copyWith(color: c.tx),
                ),
              ),
              Text(
                l10n.rdAverage(average),
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ],
          ),
        ),
        StatsCard(
          key: const Key('readiness_history'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 120, child: _Bars(scores: scores)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    short.format(first.at(12, 0)),
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                  const Spacer(),
                  Text(
                    isToday ? l10n.tabToday : short.format(day.at(12, 0)),
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  for (final (band, text) in [
                    (ReadinessBand.high, l10n.rdLegendHigh),
                    (ReadinessBand.moderate, l10n.rdLegendModerate),
                    (ReadinessBand.low, l10n.rdLegendLow),
                  ])
                    _Legend(color: readinessColors(c, band).$1, text: text),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars({required this.scores});

  final List<int?> scores;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return LayoutBuilder(
      builder: (context, box) {
        final height = box.maxHeight;
        return Stack(
          children: [
            for (final line in const [
              ReadinessRules.highFrom,
              ReadinessRules.moderateFrom,
            ])
              Positioned(
                left: 0,
                right: 0,
                bottom: height * line / 100,
                child: Container(height: 1, color: c.divider),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (i, score) in scores.indexed)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1.5),
                      child: score == null
                          ? const SizedBox.shrink()
                          : Container(
                              height: height * score / 100,
                              decoration: BoxDecoration(
                                color:
                                    readinessColors(
                                      c,
                                      readinessBandOf(score),
                                    ).$1.withValues(
                                      alpha: i == scores.length - 1 ? 1 : 0.5,
                                    ),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 5),
      Text(text, style: AppText.caption.copyWith(color: context.c.mu)),
    ],
  );
}
