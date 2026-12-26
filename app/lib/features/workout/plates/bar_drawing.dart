import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/plates/plate_loading.dart';

/// The colour a plate is drawn in, by its weight in kilograms: the
/// colours lifters know from competition plates, in the app's own tones.
Color plateColor(AppPalette c, double kilograms) {
  if (kilograms >= 22.5) return c.rd;
  if (kilograms >= 17.5) return c.bl;
  if (kilograms >= 12.5) return c.am;
  if (kilograms >= 7.5) return c.gr;
  if (kilograms >= 3.75) return c.tx;
  if (kilograms >= 1.9) return c.mu;
  return c.li;
}

/// How tall and how thick a plate is drawn, by its weight in kilograms.
Size plateSize(double kilograms) {
  if (kilograms >= 17.5) return const Size(13, 96);
  if (kilograms >= 12.5) return const Size(13, 84);
  if (kilograms >= 7.5) return const Size(12, 72);
  if (kilograms >= 3.75) return const Size(9, 56);
  if (kilograms >= 1.9) return const Size(8, 46);
  return const Size(7, 38);
}

/// A bar seen from the front with [perSide] on each end, heaviest plate
/// inside. A dumbbell handle is the same with a short grip. Shrinks to fit
/// when the plates are many.
class BarDrawing extends StatelessWidget {
  const BarDrawing({required this.perSide, this.isShort = false, super.key});

  /// The plates of one side, heaviest first.
  final List<PlateCount> perSide;

  /// A dumbbell handle rather than a long bar.
  final bool isShort;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final plates = [
      for (final size in perSide)
        for (var i = 0; i < size.count; i++) PlateShape(kilograms: size.plate),
    ];
    final collar = Container(
      width: 7,
      height: 22,
      decoration: BoxDecoration(
        color: c.mu,
        borderRadius: BorderRadius.circular(2),
      ),
    );
    const sleeveEnd = SizedBox(width: 14);
    return ExcludeSemantics(
      child: SizedBox(
        height: 104,
        width: double.infinity,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: Center(
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: c.li,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  sleeveEnd,
                  ...plates.reversed,
                  collar,
                  SizedBox(width: isShort ? 64 : 132),
                  collar,
                  ...plates,
                  sleeveEnd,
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One plate on the bar, seen edge-on.
class PlateShape extends StatelessWidget {
  const PlateShape({required this.kilograms, super.key});

  final double kilograms;

  @override
  Widget build(BuildContext context) {
    final size = plateSize(kilograms);
    return Container(
      width: size.width,
      height: size.height,
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      decoration: BoxDecoration(
        color: plateColor(context.c, kilograms),
        borderRadius: BorderRadius.circular(3.5),
      ),
    );
  }
}

/// A small sign for the plates calculator: the end of a bar with two
/// plates on it.
class PlatesGlyph extends StatelessWidget {
  const PlatesGlyph({required this.color, this.size = 18, super.key});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _GlyphPainter(color));
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on an 18 by 18 grid.
    canvas
      ..save()
      ..scale(size.shortestSide / 18);
    final paint = Paint()..color = color;
    RRect bar(double left, double top, double width, double height) =>
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, width, height),
          const Radius.circular(1.2),
        );
    canvas
      ..drawRRect(bar(1, 8, 16, 2), paint)
      ..drawRRect(bar(5, 2, 3.2, 14), paint)
      ..drawRRect(bar(10, 4.5, 2.8, 9), paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter old) => old.color != color;
}
