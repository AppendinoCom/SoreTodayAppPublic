import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/cardio_block.dart';
import '../../../domain/cardio/cardio_segment.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/cardio_text.dart';
import 'builder_text.dart';
import 'shape_strip.dart';

/// A session of the plan built from blocks, to read: its shape and each
/// block in a line.
class PlannedBlocks extends ConsumerWidget {
  const PlannedBlocks({required this.segments, super.key});

  final List<CardioSegment> segments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit = ref.watch(distanceUnitProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShapeStrip(segments: segments),
        const SizedBox(height: 8),
        for (final block in blocksOfSegments(segments))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Text(
              '${blockName(l10n, block)} · '
              '${blockLine(l10n, block, unit, l10n.localeName)}',
              style: AppText.secondary.copyWith(
                color: c.tx,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
      ],
    );
  }
}
