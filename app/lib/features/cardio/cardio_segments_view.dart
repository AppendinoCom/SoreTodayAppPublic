import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../domain/cardio/cardio_segment.dart';
import '../../domain/cardio/segment_groups.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/cardio_text.dart';
import 'cardio_labels.dart';

/// The structure of a session, a line per part: a repeat reads as
/// `6 × 400 m Hard · 1:30 Easy` with the target under it.
class CardioSegmentsView extends ConsumerWidget {
  const CardioSegmentsView({
    required this.segments,
    required this.modality,
    this.isRunWalk = false,
    super.key,
  });

  final List<CardioSegment> segments;
  final CardioModality modality;
  final bool isRunWalk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unit = ref.watch(distanceUnitProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final group in groupSegments(segments))
          _GroupLine(
            title: _title(l10n, group, unit),
            detail: targetText(l10n, group.parts.first.target, modality, unit),
            kind: group.parts.first.kind,
          ),
      ],
    );
  }

  String _title(AppLocalizations l10n, SegmentGroup group, DistanceUnit unit) {
    String part(CardioSegment s) =>
        '${segmentAmount(l10n, s, unit)} '
        '${segmentLabel(l10n, s.kind, isRunWalk: isRunWalk)}';
    final text = group.parts.map(part).join(' · ');
    return group.isRepeat ? l10n.cardioRepeats(group.count, text) : text;
  }
}

class _GroupLine extends StatelessWidget {
  const _GroupLine({
    required this.title,
    required this.detail,
    required this.kind,
  });

  final String title;
  final String detail;
  final SegmentKind kind;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final color = segmentColor(c, kind);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 34,
            margin: const EdgeInsets.only(right: 10, top: 2),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.cardTitleSm.copyWith(color: c.tx)),
                Text(detail, style: AppText.caption.copyWith(color: c.mu)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The colour a segment kind is marked with.
Color segmentColor(AppPalette c, SegmentKind kind) => switch (kind) {
  SegmentKind.warmup || SegmentKind.cooldown => c.bl,
  SegmentKind.steady => c.gr,
  SegmentKind.work => c.rd,
  SegmentKind.recovery => c.am,
};
