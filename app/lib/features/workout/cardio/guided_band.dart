import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/cardio_segment.dart';
import '../../../domain/cardio/target_range.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/cardio.dart';

/// The target of the segment a guided session is on: what part it is and
/// the time left in it, the range to stay in, and whether the heart rate
/// is in, below or above it. Calm colours: green inside, amber outside.
class GuidedBand extends StatelessWidget {
  const GuidedBand({
    required this.segment,
    required this.range,
    required this.left,
    required this.position,
    super.key,
  });

  final CardioSegment segment;

  /// The range in bpm or in words.
  final TargetRange range;

  /// Seconds left in the segment; `null` when it has no time.
  final int? left;

  /// Where the heart rate is; `null` without one, or a range in words.
  final RangePosition? position;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final (status, color) = switch (position) {
      RangePosition.inside => (l10n.cardioTargetIn, c.gr),
      RangePosition.below => (l10n.cardioTargetBelow, c.am),
      RangePosition.above => (l10n.cardioTargetAbove, c.am),
      null when range is BpmRange => (l10n.cardioTargetNoHeart, c.mu),
      null => (null, c.mu),
    };
    return Container(
      key: const Key('guided_band'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadii.cardSm),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  segmentLabel(l10n, segment.kind),
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ),
              if (left case final left?)
                Text(
                  l10n.cardioSegmentLeft(liveClock(left)),
                  key: const Key('guided_left'),
                  style: AppText.counter.copyWith(color: c.mu),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            switch (range) {
              // "Stay in 118–135 bpm"; an open range reads on its own.
              BpmRange(low: _?, high: _?) =>
                '${l10n.cardioTargetLabel} ${rangeText(l10n, range)}',
              _ => rangeText(l10n, range),
            },
            key: const Key('guided_range'),
            style: AppText.bodyLg.copyWith(
              color: c.tx,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (status != null)
            Text(
              status,
              key: const Key('guided_status'),
              style: AppText.secondary.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}
