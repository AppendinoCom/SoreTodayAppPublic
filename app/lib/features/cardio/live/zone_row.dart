import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/heart_zones.dart';
import '../../../domain/cardio/target_range.dart';
import '../../../domain/cardio/zone_live.dart';
import '../zone_colors.dart';

/// The five heart-rate zones as a row of blocks: the zone the heart rate
/// is in wide, tall and bright with its name, the other four short and
/// dimmed in their own colours, and a marker at the heart rate's place
/// within its zone: a light tick at the bright block's foot, clear of its
/// name, and a pointer under it. With no heart rate all five are short and dimmed.
/// With a [target], a bracket over the blocks of the zones to stay in.
class ZoneRow extends StatelessWidget {
  const ZoneRow({
    required this.zones,
    required this.bpm,
    required this.label,
    this.height = 56,
    this.target,
    super.key,
  });

  final HeartZones zones;
  final int? bpm;

  /// The name on the current block: `ZONE 2`.
  final String Function(int zone) label;

  /// The current block's height; the others are under half of it.
  final double height;

  /// The zones a guided segment asks to stay in, bracketed above the row.
  final ZoneSpan? target;

  /// The room above the blocks the bracket takes.
  double get _top => target == null ? 0 : 12;

  static const _gap = 6.0;
  static const _wideFlex = 4;
  static const _pointer = Size(18, 11);
  static const _duration = Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) {
    final reading = bpm;
    final place = reading == null ? null : zonePositionOf(zones, reading);
    return LayoutBuilder(
      builder: (context, constraints) {
        final total = constraints.maxWidth - _gap * 4;
        final unit = total / (place == null ? 5 : 4 + _wideFlex);
        final x = place == null
            ? null
            : (place.zone - 1) * (unit + _gap) +
                  place.position.clamp(0.04, 0.96) * unit * _wideFlex;
        return SizedBox(
          key: const Key('zone_row'),
          height: _top + height + 6 + _pointer.height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var z = 1; z <= 5; z++)
                _block(context, z, z == place?.zone, unit, place?.zone),
              if (target case final span?)
                _bracket(context, span, unit, place?.zone),
              if (x != null) ..._marker(context, x, place!.zone),
            ],
          ),
        );
      },
    );
  }

  /// Zone [zone]'s block, laid out by hand rather than in a row, so a
  /// change of width mid-animation can never overflow.
  Widget _block(
    BuildContext context,
    int zone,
    bool isCurrent,
    double unit,
    int? current,
  ) {
    final color = zoneColor(zone);
    final dim = Theme.of(context).brightness == Brightness.dark ? 0.34 : 0.3;
    final blockHeight = isCurrent ? height : height * 0.4;
    return AnimatedPositioned(
      duration: _duration,
      curve: Curves.easeOutCubic,
      left: _left(zone, unit, current),
      top: _top + (height - blockHeight) / 2,
      width: _width(zone, unit, current),
      height: blockHeight,
      child: AnimatedContainer(
        key: Key('zone_block_$zone'),
        duration: _duration,
        curve: Curves.easeOutCubic,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isCurrent ? color : color.withValues(alpha: dim),
          borderRadius: BorderRadius.circular(isCurrent ? 14 : 8),
          boxShadow: isCurrent
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: isCurrent
            ? FittedBox(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    label(zone),
                    maxLines: 1,
                    style: AppText.section.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }

  /// Where zone [zone]'s block starts, the zone [current] being wide.
  double _left(int zone, double unit, int? current) {
    final widths = (current != null && zone > current) ? 1 : 0;
    return (zone - 1) * (unit + _gap) + widths * unit * (_wideFlex - 1);
  }

  double _width(int zone, double unit, int? current) =>
      zone == current ? unit * _wideFlex : unit;

  /// The bracket over the blocks of [span], from the first one's left edge
  /// to the last one's right edge.
  Widget _bracket(BuildContext context, ZoneSpan span, double unit, int? at) {
    final from = span.from.clamp(1, 5);
    final to = span.to.clamp(from, 5);
    final left = _left(from, unit, at);
    final right = _left(to, unit, at) + _width(to, unit, at);
    return AnimatedPositioned(
      key: const Key('zone_target'),
      duration: _duration,
      curve: Curves.easeOutCubic,
      left: left,
      top: 0,
      width: right - left,
      height: 9,
      child: IgnorePointer(
        child: CustomPaint(painter: _BracketPainter(context.c.mu)),
      ),
    );
  }

  /// The tick at the bright block's foot and the pointer under it, both
  /// at [x], the heart rate's place in [zone].
  List<Widget> _marker(BuildContext context, double x, int zone) => [
    AnimatedPositioned(
      duration: _duration,
      curve: Curves.easeOutCubic,
      left: x - 1.5,
      top: _top + height * 0.72,
      height: height * 0.18,
      width: 3,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    ),
    AnimatedPositioned(
      duration: _duration,
      curve: Curves.easeOutCubic,
      left: x - _pointer.width / 2,
      top: _top + height + 6,
      width: _pointer.width,
      height: _pointer.height,
      child: CustomPaint(
        key: const Key('zone_marker'),
        painter: _PointerPainter(zoneColor(zone)),
      ),
    ),
  ];
}

/// A bracket open at the bottom: down the left side, across, down the right.
class _BracketPainter extends CustomPainter {
  const _BracketPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(1, size.height)
      ..lineTo(1, 1)
      ..lineTo(size.width - 1, 1)
      ..lineTo(size.width - 1, size.height);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_BracketPainter old) => old.color != color;
}

/// An upward triangle with rounded corners.
class _PointerPainter extends CustomPainter {
  const _PointerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
    canvas.drawPath(
      path,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_PointerPainter old) => old.color != color;
}

/// A figure with its label under it, centred: `Time In Zone`,
/// `Average Heart Rate`. The figure shrinks to fit rather than wrap.
class LiveStat extends StatelessWidget {
  const LiveStat({
    required this.label,
    required this.value,
    this.color,
    super.key,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value,
          maxLines: 1,
          style: AppText.big.copyWith(
            color: color ?? context.c.tx,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        label,
        textAlign: TextAlign.center,
        style: AppText.secondary.copyWith(color: context.c.mu),
      ),
    ],
  );
}

/// `m:ss`, or `h:mm:ss` from an hour.
String liveClock(int seconds) {
  final s = seconds < 0 ? 0 : seconds;
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final rest = (s % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$rest' : '$m:$rest';
}
