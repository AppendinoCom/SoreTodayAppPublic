import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/readiness.dart';
import '../../common/shrink_text.dart';

/// Where a value stands against its normal range.
enum DayTrend { above, within, below }

/// [part]'s value against its normal range; `null` without a range yet.
DayTrend? trendOf(ReadinessPart part) {
  final range = part.baseline?.normalRange;
  final value = part.value;
  if (range == null || value == null) return null;
  if (value > range.high) return DayTrend.above;
  if (value < range.low) return DayTrend.below;
  return DayTrend.within;
}

/// One fact of the Day hero: `Sleep  82 · 7 h 12`, with an arrow.
class DayFact extends StatelessWidget {
  const DayFact({
    required this.label,
    required this.value,
    this.trend,
    this.higherIsWorse = false,
    super.key,
  });

  final String label;
  final String value;
  final DayTrend? trend;

  /// Night heart rate: above the range is the worse side.
  final bool higherIsWorse;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final trend = this.trend;
    final worse = switch (trend) {
      DayTrend.above => higherIsWorse,
      DayTrend.below => !higherIsWorse,
      _ => false,
    };
    return Row(
      children: [
        SizedBox(
          width: 64,
          child: ShrinkText(
            label,
            style: AppText.secondary.copyWith(color: c.mu),
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.cardTitleSm.copyWith(
              color: c.tx,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (trend != null)
          Icon(
            switch (trend) {
              DayTrend.above => Icons.arrow_upward_rounded,
              DayTrend.below => Icons.arrow_downward_rounded,
              DayTrend.within => Icons.arrow_forward_rounded,
            },
            size: 16,
            color: trend == DayTrend.within
                ? c.mu
                : worse
                ? c.am
                : c.acd,
          ),
      ],
    );
  }
}

/// A small grey chip: *From your check-in*.
class DayChip extends StatelessWidget {
  const DayChip({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.divider,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.caption.copyWith(color: c.mu),
        ),
      ),
    );
  }
}

/// A question with its button in a row: *How do you feel this morning?*
/// · *Check in*.
class DayCheckInRow extends StatelessWidget {
  const DayCheckInRow({
    required this.title,
    required this.body,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String title;
  final String body;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.cardTitleSm.copyWith(color: c.tx)),
              Text(body, style: AppText.secondary.copyWith(color: c.mu)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          key: const Key('wellness_day_check_in'),
          // The theme's buttons fill the width; in a row it must not.
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: onPressed,
          child: Text(label),
        ),
      ],
    );
  }
}

/// The day's line (docs/APP_FOCUS.md 3.3) on a tinted strip.
class DayLineRow extends StatelessWidget {
  const DayLineRow({required this.text, this.calm = false, super.key});

  final String text;

  /// A High day: the strip is green rather than amber.
  final bool calm;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return DecoratedBox(
      key: const Key('wellness_day_line'),
      decoration: BoxDecoration(
        color: calm ? c.acl : c.aml,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.lightbulb_outline_rounded,
              size: 18,
              color: calm ? c.acd : c.am,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text, style: AppText.bodySm.copyWith(color: c.tx)),
            ),
          ],
        ),
      ),
    );
  }
}

/// A round tinted badge with an icon, as the cards of Today use.
class DayBadge extends StatelessWidget {
  const DayBadge({
    required this.icon,
    required this.color,
    required this.tint,
    super.key,
  });

  final IconData icon;
  final Color color;
  final Color tint;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
    child: Padding(
      padding: const EdgeInsets.all(9),
      child: Icon(icon, color: color, size: 20),
    ),
  );
}
