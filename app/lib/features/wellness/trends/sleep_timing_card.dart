import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/sleep_timing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/stats_widgets.dart';
import '../today/day_text.dart';
import '../wellness_providers.dart';
import '../wellness_text.dart';
import 'trend_providers.dart';
import 'trend_text.dart';

/// Sleep over the range (docs/APP_FOCUS.md part 4, 3): the average asleep
/// against needed, a bar a night from falling asleep to waking, how far
/// bedtime and wake time stray, and the sleep bank. A tap opens Sleep.
class SleepTimingCard extends ConsumerWidget {
  const SleepTimingCard({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final timing = ref.watch(sleepTimingProvider);
    final asleep = timing.averageAsleep;
    final needed = timing.averageNeeded;
    final facts = [
      if (timing.bedtimeSpread case final spread?)
        l10n.wtrBedtimeSpread(spread),
      if (timing.wakeSpread case final spread?) l10n.wtrWakeSpread(spread),
      bankText(l10n, timing.bank),
    ];
    return StatsCard(
      key: const Key('wellness_trend_sleep'),
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  asleep == null || needed == null
                      ? l10n.wtrNoNights
                      : l10n.wtrAsleepAgainst(
                          durationText(l10n, asleep),
                          durationText(l10n, needed),
                        ),
                  style: AppText.cardTitleSm.copyWith(color: c.tx),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.li),
            ],
          ),
          if (timing.nights.isNotEmpty) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: _TimingChart(timing: timing),
            ),
          ],
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Wrap(
              spacing: 14,
              runSpacing: 2,
              children: [
                for (final fact in facts)
                  Text(fact, style: AppText.caption.copyWith(color: c.mu)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A bar a night on a clock axis from the earliest bedtime to the latest
/// wake time, the newest on the right.
class _TimingChart extends ConsumerWidget {
  const _TimingChart({required this.timing});

  final SleepTiming timing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final span = ref.watch(trendSpanProvider);
    // Minutes from noon, so a night is one stretch.
    int fromNoon(int minute) => (minute - 12 * 60) % (24 * 60);
    var top = 24 * 60, bottom = 0;
    for (final n in timing.nights) {
      if (fromNoon(n.bedtime) < top) top = fromNoon(n.bedtime);
      if (fromNoon(n.wake) > bottom) bottom = fromNoon(n.wake);
    }
    final first = ref.watch(wellnessTodayProvider).addDays(1 - span.days);
    String clock(int fromNoonMinute) =>
        minuteClockText(context, (fromNoonMinute + 12 * 60) % (24 * 60));
    return Semantics(
      label: AppLocalizations.of(context).wtrSleepTiming,
      child: SizedBox(
        height: 96,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 52,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final at in [top, bottom])
                    Text(
                      clock(at),
                      style: AppText.caption.copyWith(
                        color: c.mu,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: CustomPaint(
                key: const Key('wellness_sleep_timing_chart'),
                painter: _TimingPainter(
                  nights: [
                    for (final n in timing.nights)
                      (
                        first.daysUntil(n.day),
                        fromNoon(n.bedtime),
                        fromNoon(n.wake),
                      ),
                  ],
                  days: span.days,
                  top: top,
                  bottom: bottom == top ? top + 1 : bottom,
                  color: c.pu,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimingPainter extends CustomPainter {
  _TimingPainter({
    required this.nights,
    required this.days,
    required this.top,
    required this.bottom,
    required this.color,
  });

  /// (slot, bedtime, wake) in minutes from noon.
  final List<(int, int, int)> nights;
  final int days;
  final int top;
  final int bottom;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final slot = size.width / days;
    final width = (slot - 2).clamp(1.5, 8.0);
    double y(int minute) => (minute - top) / (bottom - top) * size.height;
    for (final (i, (at, bed, wake)) in nights.indexed) {
      final x = (at + 0.5) * slot;
      final last = i == nights.length - 1;
      canvas.drawRRect(
        RRect.fromLTRBR(
          x - width / 2,
          y(bed),
          x + width / 2,
          y(wake),
          Radius.circular(width / 2),
        ),
        Paint()..color = color.withValues(alpha: last ? 0.9 : 0.4),
      );
    }
  }

  @override
  bool shouldRepaint(_TimingPainter old) =>
      old.nights != nights || old.color != color || old.days != days;
}
