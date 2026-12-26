import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../app/theme.dart';
import '../../../domain/stats/activity.dart';
import '../../../l10n/generated/app_localizations.dart';

/// The shade of a level of the activity map: the empty track for none,
/// then four steps up to the accent.
Color activityColor(AppPalette c, int level) => level <= 0
    ? c.seg
    : Color.lerp(c.seg, c.ac, const [0.3, 0.55, 0.8, 1.0][level - 1])!;

/// Training days as a grid: a column per week, a row per weekday, the
/// month over the week it begins in. Days outside [year] are left out.
/// A tap on a training day tells [onDay].
class ActivityHeatmap extends StatelessWidget {
  const ActivityHeatmap({
    required this.weekStarts,
    required this.log,
    required this.today,
    this.year,
    this.selected,
    this.onDay,
    this.cell = 18,
    this.gap = 4,
    this.showMonths = true,
    super.key,
  });

  final List<DateTime> weekStarts;
  final ActivityLog log;
  final DateTime today;

  /// The year shown; days of other years in its first and last week stay
  /// blank. `null` shows every day.
  final int? year;
  final DateTime? selected;
  final ValueChanged<DateTime>? onDay;
  final double cell;
  final double gap;
  final bool showMonths;

  double get _step => cell + gap;
  double get _top => showMonths ? 18 : 0;

  Size get size =>
      Size(weekStarts.length * _step - gap, _top + 7 * _step - gap);

  DateTime? _dayAt(Offset position) {
    final column = (position.dx / _step).floor();
    final row = ((position.dy - _top) / _step).floor();
    if (column < 0 || column >= weekStarts.length || row < 0 || row > 6) {
      return null;
    }
    final start = weekStarts[column];
    final day = DateTime(start.year, start.month, start.day + row);
    if (year != null && day.year != year) return null;
    return log.of(day) == null ? null : day;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final locale = AppLocalizations.of(context).localeName;
    final painter = _HeatmapPainter(
      map: this,
      palette: c,
      monthOf: DateFormat.LLL(locale).format,
      monthStyle: AppText.caption.copyWith(
        color: c.mu,
        locale: Localizations.localeOf(context),
      ),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: onDay == null
          ? null
          : (details) {
              final day = _dayAt(details.localPosition);
              if (day != null) onDay!(day);
            },
      child: RepaintBoundary(
        child: CustomPaint(size: size, painter: painter),
      ),
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  _HeatmapPainter({
    required this.map,
    required this.palette,
    required this.monthOf,
    required this.monthStyle,
  });

  final ActivityHeatmap map;
  final AppPalette palette;
  final String Function(DateTime) monthOf;
  final TextStyle monthStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(map.cell * 0.22);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (final (column, start) in map.weekStarts.indexed) {
      final x = column * map._step;
      _month(canvas, start, x);
      for (var row = 0; row < 7; row++) {
        final day = DateTime(start.year, start.month, start.day + row);
        if (map.year != null && day.year != map.year) continue;
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, map._top + row * map._step, map.cell, map.cell),
          radius,
        );
        final isFuture = day.isAfter(map.today);
        final color = activityColor(palette, map.log.levelOf(day));
        canvas.drawRRect(
          rect,
          Paint()..color = isFuture ? color.withValues(alpha: 0.4) : color,
        );
        if (day == map.selected) {
          canvas.drawRRect(rect.inflate(1.5), ring..color = palette.tx);
        } else if (day == map.today) {
          canvas.drawRRect(rect.inflate(1), ring..color = palette.acd);
        }
      }
    }
  }

  /// The month's short name over the week its first day falls in.
  void _month(Canvas canvas, DateTime start, double x) {
    if (!map.showMonths) return;
    final first = [
      for (var i = 0; i < 7; i++)
        DateTime(start.year, start.month, start.day + i),
    ].where((day) => day.day == 1).firstOrNull;
    if (first == null || (map.year != null && first.year != map.year)) return;
    final text = TextPainter(
      text: TextSpan(text: monthOf(first), style: monthStyle),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    text.paint(canvas, Offset(x, 0));
  }

  @override
  bool shouldRepaint(_HeatmapPainter old) =>
      old.map.weekStarts != map.weekStarts ||
      old.map.log != map.log ||
      old.map.selected != map.selected ||
      old.map.today != map.today ||
      old.palette != palette ||
      old.monthStyle != monthStyle;
}
