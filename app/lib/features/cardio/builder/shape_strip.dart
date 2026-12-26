import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/cardio_segment.dart';
import '../cardio_segments_view.dart';

/// The session's shape at a glance: one coloured piece per part, as wide
/// as its share of the time and as tall as its zone, in the colours the
/// live view uses.
class ShapeStrip extends StatelessWidget {
  const ShapeStrip({required this.segments, this.height = 44, super.key});

  final List<CardioSegment> segments;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final lengths = [
      for (final s in segments) s.estimatedSeconds().clamp(1, 1 << 30),
    ];
    final total = lengths.fold<int>(0, (a, b) => a + b);
    return ExcludeSemantics(
      child: SizedBox(
        key: const Key('builder_shape'),
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, s) in segments.indexed)
              Expanded(
                flex: total == 0
                    ? 1
                    : (lengths[i] * 1000 ~/ total).clamp(1, 1000),
                child: Container(
                  height: height * (0.3 + 0.7 * s.target.zoneSpan.to / 5),
                  margin: const EdgeInsets.symmetric(horizontal: 0.5),
                  decoration: BoxDecoration(
                    color: segmentColor(c, s.kind),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
