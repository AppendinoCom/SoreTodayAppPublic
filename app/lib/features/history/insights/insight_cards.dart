import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../domain/stats/periods.dart';
import '../../../domain/stats/volume_period.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/recovery/body_figure.dart';
import '../../common/stats/muscle_labels.dart';
import '../../common/stats/stats_widgets.dart';
import 'activity_heatmap.dart';
import 'insight_providers.dart';
import 'volume_widgets.dart';

/// The last weeks of the activity map, as many as fit, and this year's
/// count; a tap opens the whole map.
class ActivityCard extends ConsumerWidget {
  const ActivityCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final firstWeekday = firstWeekdayOf(context);
    final log = ref.watch(activityLogProvider).value;
    final year = ref.watch(activityYearProvider((now.year, firstWeekday)));
    final run = ref.watch(currentWeekRunProvider(firstWeekday));
    final thisWeek = weekStartOf(now, firstWeekday: firstWeekday);
    return _InsightCard(
      key: const Key('activity_card'),
      title: l10n.actTitle,
      lines: [
        if (year != null) l10n.actCardYear(year.workouts),
        l10n.actCardRun(run),
      ],
      onTap: () => context.push(activityRoute),
      previewBelow: true,
      preview: log == null
          ? const SizedBox(height: 88)
          : LayoutBuilder(
              builder: (context, constraints) {
                const cell = 10.0, gap = 3.0;
                final weeks = ((constraints.maxWidth + gap) / (cell + gap))
                    .floor();
                return ActivityHeatmap(
                  key: const Key('activity_card_map'),
                  weekStarts: [
                    for (var back = weeks - 1; back >= 0; back--)
                      addWeeks(thisWeek, -back),
                  ],
                  log: log,
                  today: dayOf(now),
                  cell: cell,
                  gap: gap,
                  showMonths: false,
                );
              },
            ),
    );
  }
}

/// This week's sets per muscle on the figure and the muscles that got
/// most; a tap opens the muscle volume.
class MuscleVolumeCard extends ConsumerWidget {
  const MuscleVolumeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final period = volumePeriodOf(
      VolumeRange.thisWeek,
      now: ref.watch(clockProvider)(),
      firstWeekday: firstWeekdayOf(context),
    );
    final volume = ref.watch(muscleVolumeProvider(period));
    final top = volume?.ranked.take(3).toList() ?? const <String>[];
    return _InsightCard(
      key: const Key('muscle_volume_card'),
      title: l10n.volTitle,
      lines: [
        if (top.isEmpty)
          l10n.volCardNone
        else
          l10n.volCardTop(
            [
              for (final muscle in top)
                '${muscleLabel(l10n, muscle)} '
                    '${formatSets(volume!.perWeek(muscle), l10n.localeName)}',
            ].join(', '),
          ),
      ],
      onTap: () => context.push(muscleVolumeRoute),
      preview: SizedBox(
        height: 96,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final side in BodySide.values)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: BodyFigure.colored(
                  side: side,
                  colorOf: (muscle) =>
                      volumeColor(c, volume?.perWeek(muscle) ?? 0),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.title,
    required this.lines,
    required this.preview,
    required this.onTap,
    this.previewBelow = false,
    super.key,
  });

  final String title;
  final List<String> lines;
  final Widget preview;
  final VoidCallback onTap;

  /// The preview under the words, across the card, instead of left of
  /// them.
  final bool previewBelow;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final words = Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.cardTitle.copyWith(color: c.tx)),
              const SizedBox(height: 4),
              for (final line in lines)
                Text(
                  line,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
            ],
          ),
        ),
        Icon(Icons.chevron_right_rounded, size: 22, color: c.li),
      ],
    );
    return StatsCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
      child: previewBelow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                words,
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: preview,
                ),
              ],
            )
          : Row(
              children: [
                preview,
                const SizedBox(width: 14),
                Expanded(child: words),
              ],
            ),
    );
  }
}
