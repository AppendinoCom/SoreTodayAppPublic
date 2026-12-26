import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/gps/gps_route.dart';

/// A route drawn on its own: a line on a plain background, no map, no
/// tiles, nothing sent anywhere. North is up; a gap in the route (a lost
/// signal, a pause by hand) is a gap in the line. Green dot at the start,
/// a ringed dot at the end.
class RouteDrawing extends StatelessWidget {
  const RouteDrawing({required this.route, this.height = 200, super.key});

  final GpsRoute route;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      key: const Key('route_drawing'),
      height: height,
      decoration: BoxDecoration(
        color: c.seg,
        borderRadius: BorderRadius.circular(AppRadii.cardSm),
      ),
      child: CustomPaint(
        painter: _RoutePainter(
          route,
          line: c.ac,
          start: c.gr,
          end: c.tx,
          dot: c.card,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  _RoutePainter(
    this.route, {
    required this.line,
    required this.start,
    required this.end,
    required this.dot,
  });

  final GpsRoute route;
  final Color line;
  final Color start;
  final Color end;
  final Color dot;

  @override
  void paint(Canvas canvas, Size size) {
    final projected = projectRoute(route, size, padding: 16);
    if (projected.isEmpty) return;
    final paint = Paint()
      ..color = line
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    for (final section in projected) {
      if (section.length < 2) continue;
      final path = Path()..moveTo(section.first.dx, section.first.dy);
      for (final point in section.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
    _dot(canvas, projected.first.first, start);
    _dot(canvas, projected.last.last, end);
  }

  void _dot(Canvas canvas, Offset at, Color color) {
    canvas
      ..drawCircle(at, 7, Paint()..color = dot)
      ..drawCircle(at, 5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_RoutePainter old) =>
      old.route != route || old.line != line;
}

/// [route]'s sections in [size], scaled to fit with [padding] and
/// centred, the same scale both ways (an equirectangular projection at the
/// route's latitude: true to shape for anything a person runs or rides).
List<List<Offset>> projectRoute(
  GpsRoute route,
  Size size, {
  double padding = 0,
}) {
  final points = route.points.toList();
  if (points.isEmpty || size.isEmpty) return const [];
  final midLat =
      points.map((p) => p.latitude).reduce((a, b) => a + b) / points.length;
  final xScale = math.cos(midLat * math.pi / 180);
  double x(TrackPoint p) => p.longitude * xScale;
  double y(TrackPoint p) => -p.latitude;
  final minX = points.map(x).reduce(math.min);
  final maxX = points.map(x).reduce(math.max);
  final minY = points.map(y).reduce(math.min);
  final maxY = points.map(y).reduce(math.max);
  final width = size.width - 2 * padding;
  final height = size.height - 2 * padding;
  final spanX = math.max(maxX - minX, 1e-9);
  final spanY = math.max(maxY - minY, 1e-9);
  final scale = math.min(width / spanX, height / spanY);
  final offsetX = padding + (width - spanX * scale) / 2;
  final offsetY = padding + (height - spanY * scale) / 2;
  return [
    for (final section in route.sections)
      [
        for (final p in section)
          Offset(
            offsetX + (x(p) - minX) * scale,
            offsetY + (y(p) - minY) * scale,
          ),
      ],
  ];
}
