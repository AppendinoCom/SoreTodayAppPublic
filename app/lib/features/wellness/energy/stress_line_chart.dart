import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/stress_line.dart';
import '../../../l10n/generated/app_localizations.dart';

/// *Stress, 14 days* (docs/WELLNESS.md §7.1, board E3): the heading with
/// the average and the scale, then the line of the answers on 1 … 5. A day
/// without a check-in is a gap.
class StressLineSection extends StatelessWidget {
  const StressLineSection({
    required this.line,
    required this.isToday,
    super.key,
  });

  final StressLine line;

  /// The line ends today: its last label reads *Today*.
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final average = NumberFormat(
      '0.0',
      l10n.localeName,
    ).format(line.average ?? 0);
    final date = DateFormat.MMMd(l10n.localeName);
    final middle = line.start.addDays(StressLine.days ~/ 2 - 1);
    return Column(
      key: const Key('wellness_stress_line'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 8,
          children: [
            Text(
              l10n.stTitle,
              style: AppText.cardTitleSm.copyWith(
                color: c.tx,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              l10n.stAverage(average),
              style: AppText.caption.copyWith(color: c.mu),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Semantics(
          key: const Key('stress_line_chart'),
          label: l10n.stChartLabel(line.answered, average),
          excludeSemantics: true,
          child: SizedBox(
            height: 96,
            child: CustomPaint(
              painter: _StressPainter(
                answers: line.answers,
                palette: c,
                style: AppText.caption.copyWith(
                  color: c.mu,
                  fontSize: 11,
                  locale: Localizations.localeOf(context),
                ),
                labels: (
                  date.format(line.start.at(12, 0)),
                  date.format(middle.at(12, 0)),
                  isToday ? l10n.stToday : date.format(line.end.at(12, 0)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StressPainter extends CustomPainter {
  _StressPainter({
    required this.answers,
    required this.palette,
    required this.style,
    required this.labels,
  });

  final List<int?> answers;
  final AppPalette palette;
  final TextStyle style;
  final (String, String, String) labels;

  static const _left = 18.0;
  static const _top = 8.0;
  static const _bottom = 18.0;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width - _left - 6;
    final height = size.height - _top - _bottom;
    double x(int i) => _left + i / (answers.length - 1) * width;
    double y(int v) => _top + height - (v - 1) / 4 * height;
    _grid(canvas, size, y);
    final line = Paint()
      ..color = palette.bl
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    for (var i = 1; i < answers.length; i++) {
      final a = answers[i - 1], b = answers[i];
      if (a == null || b == null) continue;
      canvas.drawLine(Offset(x(i - 1), y(a)), Offset(x(i), y(b)), line);
    }
    final last = answers.length - 1;
    for (var i = 0; i < answers.length; i++) {
      final v = answers[i];
      if (v == null) continue;
      final at = Offset(x(i), y(v));
      final r = i == last ? 4.5 : 3.0;
      canvas.drawCircle(
        at,
        r,
        Paint()..color = i == last ? palette.bl : palette.card,
      );
      canvas.drawCircle(at, r, line);
    }
    _text(canvas, labels.$1, Offset(x(0), size.height - 14), 0);
    _text(
      canvas,
      labels.$2,
      Offset(x(StressLine.days ~/ 2 - 1), size.height - 14),
      0.5,
    );
    _text(canvas, labels.$3, Offset(x(last), size.height - 14), 1);
  }

  void _grid(Canvas canvas, Size size, double Function(int) y) {
    final dash = Paint()
      ..color = palette.bds
      ..strokeWidth = 1;
    for (final g in const [1, 3, 5]) {
      final at = y(g);
      for (var from = _left; from < size.width; from += 7) {
        canvas.drawLine(
          Offset(from, at),
          Offset((from + 3).clamp(0, size.width), at),
          dash,
        );
      }
      _text(canvas, '$g', Offset(0, at - 7), 0);
    }
  }

  /// [text] at [at], its left edge, middle or right edge there for an
  /// [anchor] of 0, 0.5 or 1.
  void _text(Canvas canvas, String text, Offset at, double anchor) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at.translate(-painter.width * anchor, 0));
  }

  @override
  bool shouldRepaint(_StressPainter old) =>
      old.answers != answers || old.palette != palette || old.labels != labels;
}
