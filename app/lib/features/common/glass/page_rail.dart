import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import 'side_rail.dart';

/// How many buttons fit between the clock and what stands below them, and
/// how far apart they are.
({int count, double gap}) railFit(int buttons, double room) {
  const least = 2.0;
  final fits = math.max(
    0,
    ((room + least) / (SideRail.button + least)).floor(),
  );
  final count = math.min(buttons, fits);
  if (count < 2) return (count: count, gap: SideRail.gap);
  final spare = (room - count * SideRail.button) / (count - 1);
  return (count: count, gap: spare.clamp(least, SideRail.gap));
}

/// The buttons of a page on the [SideRail], from the clock down: the way
/// back first, then its actions, each on a round plate.
class PageRail extends StatelessWidget {
  const PageRail({
    required this.rail,
    required this.gap,
    required this.buttons,
    super.key,
  });

  final SideRail rail;
  final double gap;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    final edge = rail.edgeGap(SideRail.button);
    return Positioned(
      key: const ValueKey('page_rail'),
      top: rail.top,
      left: rail.isLeft ? edge : null,
      right: rail.isLeft ? null : edge,
      width: SideRail.button,
      child: Material(
        type: MaterialType.transparency,
        child: IconTheme.merge(
          data: IconThemeData(color: context.c.tx),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final button in buttons)
                RailPlate(
                  gap: gap,
                  color: context.c.card,
                  rim: Glass.rimOf(context, Glass.levelOf(context)),
                  shadows: context.shadows.card,
                  child: button,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A round plate under one button of the rail, with [gap] below it. A
/// button that shows nothing just now (the rest timer with no rest) gets
/// no plate and takes no room.
class RailPlate extends SingleChildRenderObjectWidget {
  const RailPlate({
    required this.gap,
    required this.color,
    required this.rim,
    required this.shadows,
    required Widget super.child,
    super.key,
  });

  final double gap;
  final Color color;
  final Color rim;
  final List<BoxShadow> shadows;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderRailPlate(gap: gap, color: color, rim: rim, shadows: shadows);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderRailPlate renderObject,
  ) => renderObject.update(gap: gap, color: color, rim: rim, shadows: shadows);
}

/// Lays out and paints a [RailPlate].
class RenderRailPlate extends RenderShiftedBox {
  RenderRailPlate({
    required this._gap,
    required this._color,
    required this._rim,
    required this._shadows,
  }) : super(null);

  double _gap;
  Color _color;
  Color _rim;
  List<BoxShadow> _shadows;

  void update({
    required double gap,
    required Color color,
    required Color rim,
    required List<BoxShadow> shadows,
  }) {
    _color = color;
    _rim = rim;
    _shadows = shadows;
    if (_gap == gap) return markNeedsPaint();
    _gap = gap;
    markNeedsLayout();
  }

  static const _plate = Size.square(SideRail.button);

  /// A button may be a little larger than its plate: it is centred on it.
  static const _loose = BoxConstraints(maxWidth: 56, maxHeight: 56);

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_loose, parentUsesSize: true);
    if (child.size.isEmpty) {
      size = constraints.constrain(Size.zero);
      return;
    }
    size = constraints.constrain(Size(SideRail.button, SideRail.button + _gap));
    (child.parentData! as BoxParentData).offset = Offset(
      (_plate.width - child.size.width) / 2,
      (_plate.height - child.size.height) / 2,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || child!.size.isEmpty) return;
    final circle = offset & _plate;
    final center = circle.center;
    const radius = SideRail.button / 2;
    for (final shadow in _shadows) {
      context.canvas.drawCircle(
        center + shadow.offset,
        radius + shadow.spreadRadius,
        shadow.toPaint(),
      );
    }
    context.canvas
      ..drawCircle(center, radius, Paint()..color = _color)
      ..drawCircle(
        center,
        radius - 0.5,
        Paint()
          ..color = _rim
          ..style = PaintingStyle.stroke,
      );
    super.paint(context, offset);
  }
}
