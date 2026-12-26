import 'package:material_ui/material_ui.dart';

import 'equipment_icons/equipment_glyphs.dart';
import 'equipment_icons/glyph_pen.dart';

/// A line drawing of a piece of equipment, in [color]. [equipment] is an
/// item of the gym catalogue (`domain/gym/equipment_catalogue.dart`), an
/// icon key of one, or an id of the coarse vocabulary
/// (`domain/library/equipment.dart`). An id without a drawing, and no id,
/// show a dumbbell.
class EquipmentGlyph extends StatelessWidget {
  const EquipmentGlyph(
    this.equipment, {
    required this.color,
    this.size = 24,
    super.key,
  });

  final String? equipment;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _GlyphPainter(equipment, color),
  );
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.equipment, this.color);

  final String? equipment;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Every glyph is drawn on a 24 by 24 grid.
    canvas
      ..save()
      ..scale(size.shortestSide / 24);
    glyphOf(equipment)(GlyphPen(canvas, color));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.equipment != equipment || old.color != color;
}
