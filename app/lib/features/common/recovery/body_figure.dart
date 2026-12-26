import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import 'body_shapes.dart';

export 'body_shapes.dart' show BodySide;

/// The colour of a muscle that is [freshness] recovered, from 0 to 1:
/// red when used up, through amber and green to the app's teal when
/// fresh.
Color freshnessColor(AppPalette c, double freshness) {
  final stops = [(0.0, c.rd), (0.4, c.am), (0.75, c.gr), (1.0, c.ac)];
  final f = freshness.clamp(0.0, 1.0);
  for (var i = 1; i < stops.length; i++) {
    final (from, low) = stops[i - 1];
    final (to, high) = stops[i];
    if (f <= to) return Color.lerp(low, high, (f - from) / (to - from))!;
  }
  return c.ac;
}

/// A closed curve through [corners], bending softly at each of them.
Path roundedOutline(List<Offset> corners, {double tension = 0.5}) {
  final count = corners.length;
  final path = Path()..moveTo(corners[0].dx, corners[0].dy);
  for (var i = 0; i < count; i++) {
    final before = corners[(i - 1 + count) % count];
    final from = corners[i];
    final to = corners[(i + 1) % count];
    final after = corners[(i + 2) % count];
    final leave = from + (to - before) * (tension / 3);
    final arrive = to - (after - from) * (tension / 3);
    path.cubicTo(leave.dx, leave.dy, arrive.dx, arrive.dy, to.dx, to.dy);
  }
  return path..close();
}

List<Offset> _mirrored(List<Offset> corners) => [
  for (final corner in corners)
    Offset(bodyFigureSize.width - corner.dx, corner.dy),
];

/// The outlines of one muscle of the figure, in the figure's own box.
class _MusclePaths {
  _MusclePaths(MuscleShape shape)
    : muscle = shape.muscle,
      paths = [
        roundedOutline(shape.corners),
        if (shape.isPaired) roundedOutline(_mirrored(shape.corners)),
      ];

  final String muscle;
  final List<Path> paths;
}

final _muscles = {
  for (final side in BodySide.values)
    side: [for (final shape in musclesOf(side)) _MusclePaths(shape)],
};

final Path _body = () {
  final path = Path()..addOval(bodyHead);
  for (final part in bodyOutline) {
    path
      ..addPath(roundedOutline(part), Offset.zero)
      ..addPath(roundedOutline(_mirrored(part)), Offset.zero);
  }
  return path;
}();

/// A body seen from the front or the back, each muscle in the colour of
/// how recovered it is, or in a colour of the caller's
/// ([BodyFigure.colored]). A tap on a muscle tells [onMuscle] its name.
class BodyFigure extends StatelessWidget {
  const BodyFigure({
    required this.side,
    required double Function(String muscle) this.freshnessOf,
    this.selected,
    this.onMuscle,
    super.key,
  }) : colorOf = null;

  /// The figure with each muscle in the colour [colorOf] gives it.
  const BodyFigure.colored({
    required this.side,
    required Color Function(String muscle) this.colorOf,
    this.selected,
    this.onMuscle,
    super.key,
  }) : freshnessOf = null;

  final BodySide side;

  /// How recovered a muscle of the vocabulary is, from 0 to 1.
  final double Function(String muscle)? freshnessOf;

  /// The colour of a muscle of the vocabulary, instead of its freshness.
  final Color Function(String muscle)? colorOf;

  /// The muscle to mark, if any.
  final String? selected;
  final ValueChanged<String>? onMuscle;

  String? _muscleAt(Offset position, Size size) {
    final scale = size.width / bodyFigureSize.width;
    final point = position / scale;
    for (final muscle in _muscles[side]!.reversed) {
      if (muscle.paths.any((path) => path.contains(point))) {
        return muscle.muscle;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final figure = AspectRatio(
      aspectRatio: bodyFigureSize.aspectRatio,
      child: LayoutBuilder(
        builder: (context, constraints) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: onMuscle == null
              ? null
              : (details) {
                  final muscle = _muscleAt(
                    details.localPosition,
                    constraints.biggest,
                  );
                  if (muscle != null) onMuscle!(muscle);
                },
          child: CustomPaint(
            painter: _FigurePainter(
              muscles: _muscles[side]!,
              colors: {
                for (final muscle in _muscles[side]!)
                  muscle.muscle:
                      colorOf?.call(muscle.muscle) ??
                      freshnessColor(c, freshnessOf!(muscle.muscle)),
              },
              body: Color.lerp(c.seg, c.li, 0.3)!,
              gap: c.card,
              mark: c.tx,
              selected: selected,
            ),
          ),
        ),
      ),
    );
    return RepaintBoundary(child: figure);
  }
}

class _FigurePainter extends CustomPainter {
  _FigurePainter({
    required this.muscles,
    required this.colors,
    required this.body,
    required this.gap,
    required this.mark,
    required this.selected,
  });

  final List<_MusclePaths> muscles;
  final Map<String, Color> colors;
  final Color body;
  final Color gap;
  final Color mark;
  final String? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / bodyFigureSize.width;
    canvas
      ..save()
      ..scale(scale);
    canvas.drawPath(_body, Paint()..color = body);
    final seam = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeJoin = StrokeJoin.round
      ..color = gap;
    for (final muscle in muscles) {
      final fill = Paint()..color = colors[muscle.muscle]!;
      for (final path in muscle.paths) {
        canvas
          ..drawPath(path, fill)
          ..drawPath(path, seam);
      }
    }
    if (selected != null) {
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeJoin = StrokeJoin.round
        ..color = mark;
      for (final muscle in muscles) {
        if (muscle.muscle != selected) continue;
        for (final path in muscle.paths) {
          canvas.drawPath(path, ring);
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FigurePainter old) =>
      old.muscles != muscles ||
      old.selected != selected ||
      old.body != body ||
      old.gap != gap ||
      old.mark != mark ||
      !_sameColors(old.colors, colors);

  static bool _sameColors(Map<String, Color> a, Map<String, Color> b) {
    if (a.length != b.length) return false;
    for (final MapEntry(:key, :value) in a.entries) {
      if (b[key] != value) return false;
    }
    return true;
  }
}
