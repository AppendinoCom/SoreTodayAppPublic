import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/biomarkers.dart';

/// The normal range of a tile as a shaded part of a track, with the value
/// as a dot on it (board B1). Without a range only the empty track shows.
class RangeStrip extends StatelessWidget {
  const RangeStrip({
    required this.value,
    required this.range,
    required this.mark,
    super.key,
  });

  final double value;
  final MarkerRange? range;
  final MarkerMark? mark;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      // A box of its own height, so the tile's intrinsic height counts it.
      child: SizedBox(
        height: 14,
        width: double.infinity,
        child: CustomPaint(
          key: const Key('range_strip'),
          painter: _StripPainter(
            value: value,
            range: range,
            track: c.seg,
            band: c.ac.withValues(alpha: 0.28),
            dot: mark == MarkerMark.worse ? c.am : c.ac,
            rim: c.card,
          ),
        ),
      ),
    );
  }
}

class _StripPainter extends CustomPainter {
  const _StripPainter({
    required this.value,
    required this.range,
    required this.track,
    required this.band,
    required this.dot,
    required this.rim,
  });

  final double value;
  final MarkerRange? range;
  final Color track, band, dot, rim;

  /// The track runs this many range widths past each end of the range.
  static const _margin = 0.9;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    void bar(double from, double to, Color color) => canvas.drawRRect(
      RRect.fromLTRBR(from, mid - 3, to, mid + 3, const Radius.circular(3)),
      Paint()..color = color,
    );
    bar(0, size.width, track);
    final range = this.range;
    if (range == null) return;
    final span = (range.high - range.low).abs();
    final width = span == 0 ? 1.0 : span;
    final start = range.low - width * _margin;
    final end = range.high + width * _margin;
    double at(double x) =>
        ((x - start) / (end - start)).clamp(0.03, 0.97) * size.width;
    bar(at(range.low), at(range.high), band);
    final centre = Offset(at(value), mid);
    canvas
      ..drawCircle(centre, 7, Paint()..color = rim)
      ..drawCircle(centre, 4.5, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_StripPainter old) =>
      old.value != value ||
      old.range != range ||
      old.dot != dot ||
      old.track != track;
}
