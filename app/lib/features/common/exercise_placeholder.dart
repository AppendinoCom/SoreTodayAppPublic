import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/library/muscles.dart';
import 'equipment_glyph.dart';

/// The two colours a part of the body is shown in: [ink] for drawings
/// and text, [tint] for the surface under them.
typedef RegionColors = ({Color ink, Color tint});

/// The colours of the part of the body [muscle] belongs to; neutral for
/// no muscle and for one the vocabulary does not know.
RegionColors regionColorsOf(BuildContext context, String? muscle) {
  final c = context.c;
  final region = muscle == null ? MuscleRegion.other : muscleRegionOf(muscle);
  return switch (region) {
    MuscleRegion.chest => (ink: c.bl, tint: c.bll),
    MuscleRegion.back => (ink: c.acd, tint: c.acl),
    MuscleRegion.shoulders => (ink: c.pu, tint: c.pul),
    MuscleRegion.arms => (ink: c.am, tint: c.aml),
    MuscleRegion.core => (ink: c.ex, tint: c.exl),
    MuscleRegion.legs => (ink: c.gr, tint: c.grl),
    MuscleRegion.cardio => (ink: c.rd, tint: c.rdl),
    MuscleRegion.other => (ink: c.mu, tint: c.seg),
  };
}

/// What stands in for the picture of an exercise that has none: a tile
/// in the colour of its part of the body with a drawing of what it is
/// done with. Fills the space it is given.
class ExercisePlaceholder extends StatelessWidget {
  const ExercisePlaceholder({
    this.muscle,
    this.equipment,
    this.glyphSize = 26,
    this.glyphAlignment = Alignment.center,
    super.key,
  });

  /// The exercise's main muscle group.
  final String? muscle;

  /// The equipment the exercise is known by.
  final String? equipment;
  final double glyphSize;
  final Alignment glyphAlignment;

  @override
  Widget build(BuildContext context) {
    final colors = regionColorsOf(context, muscle);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.tint,
            Color.alphaBlend(colors.ink.withValues(alpha: 0.16), colors.tint),
          ],
        ),
      ),
      child: CustomPaint(
        painter: _HaloPainter(colors.ink.withValues(alpha: 0.07)),
        child: Align(
          alignment: glyphAlignment,
          child: EquipmentGlyph(equipment, color: colors.ink, size: glyphSize),
        ),
      ),
    );
  }
}

/// A soft disc that leans out of the lower right corner.
class _HaloPainter extends CustomPainter {
  const _HaloPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawCircle(
        Offset(size.width * 0.86, size.height * 0.9),
        size.height * 0.72,
        Paint()..color = color,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_HaloPainter old) => old.color != color;
}
