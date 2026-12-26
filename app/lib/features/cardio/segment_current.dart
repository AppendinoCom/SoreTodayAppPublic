import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../domain/cardio/cardio_segment.dart';
import '../../domain/cardio/segment_clock.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/cardio_text.dart';
import 'cardio_labels.dart';
import 'cardio_segments_view.dart';

/// The segment on in a structured session: what it is, the time it has
/// left (or the distance to go) and its target.
class SegmentCurrent extends ConsumerWidget {
  const SegmentCurrent({
    required this.segment,
    required this.clock,
    required this.now,
    required this.modality,
    required this.isRunWalk,
    this.toGo,
    super.key,
  });

  final CardioSegment segment;
  final SegmentClock clock;
  final DateTime now;
  final CardioModality modality;
  final bool isRunWalk;

  /// Metres of a segment by distance still to cover, as GPS measures.
  final num? toGo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit = ref.watch(distanceUnitProvider);
    final shown = clock.settle(now);
    final left = shown.index == clock.index ? clock.left(now) : 0;
    final metersLeft = toGo;
    final counter = left != null
        ? formatStopwatch(left.clamp(0, 1 << 30))
        : metersLeft != null
        ? l10n.gpsToGo(
            formatDistance(metersLeft.clamp(0, 1 << 30), unit, l10n.localeName),
          )
        : l10n.cardioTimerGo(segmentAmount(l10n, segment, unit));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                segmentLabel(l10n, segment.kind, isRunWalk: isRunWalk),
                style: AppText.section.copyWith(
                  color: segmentColor(c, segment.kind),
                ),
              ),
            ),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  counter,
                  key: const Key('cardio_segment_counter'),
                  style: AppText.big.copyWith(
                    color: c.tx,
                    fontFamily: AppFonts.mono,
                    fontSize: 30,
                  ),
                ),
              ),
            ),
          ],
        ),
        Text(
          targetText(l10n, segment.target, modality, unit),
          style: AppText.secondary.copyWith(color: c.tx),
        ),
        if (left == null && clock.isStarted)
          Text(
            formatStopwatch(clock.inSegment(now)),
            style: AppText.counter.copyWith(color: c.mu),
          ),
      ],
    );
  }
}
