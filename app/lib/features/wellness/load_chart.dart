import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/wellness/load_points.dart';
import '../../domain/wellness/load_rules.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/stats_widgets.dart';
import 'training_load_card.dart' show LoadLegend;

/// The band edges of the ratio scale: five bands of equal width.
const _edges = [
  0.5,
  steadyFrom,
  buildingFrom,
  pushingFrom,
  overreachingFrom,
  1.8,
];

/// The ratio on the status bands (L1): below, steady, building, pushing,
/// overreaching, with a ring where this week stands.
class RatioScale extends StatelessWidget {
  const RatioScale({required this.ratio, super.key});

  final double ratio;

  /// Where [value] falls along the scale, 0 to 1.
  static double place(double value) {
    final band = 1 / (_edges.length - 1);
    for (var i = 0; i < _edges.length - 1; i++) {
      if (value < _edges[i + 1] || i == _edges.length - 2) {
        final within = (value - _edges[i]) / (_edges[i + 1] - _edges[i]);
        return ((i + within.clamp(0.0, 1.0)) * band).clamp(0.0, 1.0);
      }
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final colors = [c.divider, c.acl, c.ac, c.am, c.rd];
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final band = width / colors.length;
        final at = place(ratio) * width;
        return SizedBox(
          height: 40,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Row(
                children: [
                  for (final color in colors)
                    Expanded(
                      child: Container(
                        height: 12,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                ],
              ),
              for (var i = 1; i < colors.length; i++)
                Positioned(
                  left: band * i - 20,
                  width: 40,
                  top: 20,
                  child: Text(
                    _edges[i].toString(),
                    textAlign: TextAlign.center,
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                ),
              Positioned(
                key: const Key('strain_ratio_marker'),
                left: at - 11,
                top: -6,
                child: Container(
                  width: 22,
                  height: 24,
                  decoration: BoxDecoration(
                    color: c.card,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: c.tx, width: 3),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The last six 7-day blocks, lifting and cardio stacked, against the
/// usual week once there is one.
class LoadChartCard extends StatelessWidget {
  const LoadChartCard({
    required this.weeks,
    required this.usual,
    required this.ticks,
    super.key,
  });

  /// Oldest first; the last block ends on the day looked at.
  final List<DayLoad> weeks;
  final double? usual;

  /// A label under each block, or `null` for none.
  final List<String?> ticks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return StatsCard(
      key: const Key('strain_chart'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.wlSixWeeks,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ),
              Text(
                l10n.wlBlocks,
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 200,
            width: double.infinity,
            child: CustomPaint(
              painter: _ChartPainter(
                weeks: weeks,
                usual: usual,
                ticks: ticks,
                palette: c,
                locale: Localizations.localeOf(context),
                labels: [
                  l10n.wlStatusBelow,
                  l10n.wlStatusSteady,
                  l10n.wlStatusBuilding,
                  l10n.wlStatusPushing,
                  l10n.wlStatusOverreaching,
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            children: [
              LoadLegend(color: c.ac, text: l10n.wlLifting),
              LoadLegend(color: c.bl, text: l10n.wlCardio),
              if (usual != null)
                LoadLegend(color: c.tx, text: l10n.wlUsualWeek),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.weeks,
    required this.usual,
    required this.ticks,
    required this.palette,
    required this.locale,
    required this.labels,
  });

  final List<DayLoad> weeks;
  final double? usual;
  final List<String?> ticks;
  final AppPalette palette;
  final Locale locale;

  /// The names of the bands, lowest first.
  final List<String> labels;

  static const _left = 34.0;
  static const _bottom = 22.0;

  @override
  void paint(Canvas canvas, Size size) {
    final usual = this.usual;
    final right = usual == null ? 0.0 : 86.0;
    final plot = Rect.fromLTRB(
      _left,
      4,
      size.width - right,
      size.height - _bottom,
    );
    final most = weeks.fold(0.0, (m, w) => math.max(m, w.total));
    final top = math.max(most, (usual ?? 0) * 1.7) * 1.08;
    if (top <= 0) return;
    double y(double value) => plot.bottom - value / top * plot.height;
    if (usual != null) _bands(canvas, plot, usual, y);
    _grid(canvas, plot, top, y);
    final slot = plot.width / weeks.length;
    for (var i = 0; i < weeks.length; i++) {
      final last = i == weeks.length - 1;
      final x = plot.left + slot * i + slot * 0.22;
      final w = slot * 0.56;
      final lift = Rect.fromLTRB(x, y(weeks[i].lifting), x + w, plot.bottom);
      final cardio = Rect.fromLTRB(x, y(weeks[i].total), x + w, lift.top);
      canvas.drawRect(
        lift,
        Paint()..color = last ? palette.ac : palette.ac.withValues(alpha: 0.45),
      );
      canvas.drawRect(
        cardio,
        Paint()..color = last ? palette.bl : palette.bl.withValues(alpha: 0.45),
      );
      final tick = i < ticks.length ? ticks[i] : null;
      if (tick != null) {
        _text(
          canvas,
          tick,
          Offset(x + w / 2, plot.bottom + 12),
          last ? palette.tx : palette.mu,
          centered: true,
        );
      }
    }
    if (usual != null) _dashed(canvas, plot, y(usual));
  }

  void _bands(
    Canvas canvas,
    Rect plot,
    double usual,
    double Function(double) y,
  ) {
    final fills = [
      Colors.transparent,
      palette.acl.withValues(alpha: 0.5),
      palette.acl,
      palette.aml,
      palette.rdl,
    ];
    final edges = [
      0.0,
      steadyFrom,
      buildingFrom,
      pushingFrom,
      overreachingFrom,
      99.0,
    ];
    for (var i = 0; i < fills.length; i++) {
      final low = math.max(y(edges[i] * usual), plot.top);
      final high = math.max(y(edges[i + 1] * usual), plot.top);
      if (low <= plot.top) continue;
      canvas.drawRect(
        Rect.fromLTRB(plot.left, high, plot.right, low),
        Paint()..color = fills[i],
      );
      _text(
        canvas,
        labels[i],
        Offset(plot.right + 8, (low + high) / 2),
        palette.mu,
        alignLeft: true,
      );
    }
  }

  void _grid(Canvas canvas, Rect plot, double top, double Function(double) y) {
    final step = _step(top);
    for (var value = step; value < top; value += step) {
      canvas.drawLine(
        Offset(plot.left, y(value)),
        Offset(plot.right, y(value)),
        Paint()
          ..color = palette.divider
          ..strokeWidth = 1,
      );
      _text(
        canvas,
        '${value.round()}',
        Offset(plot.left - 6, y(value)),
        palette.mu,
      );
    }
  }

  /// A round step that gives two to four grid lines.
  double _step(double top) {
    for (final step in [10.0, 25.0, 50.0, 100.0, 200.0, 250.0, 500.0, 1000.0]) {
      if (top / step <= 4) return step;
    }
    return 2000;
  }

  void _dashed(Canvas canvas, Rect plot, double at) {
    final paint = Paint()
      ..color = palette.tx
      ..strokeWidth = 1.6;
    for (var x = plot.left; x < plot.right; x += 8) {
      canvas.drawLine(
        Offset(x, at),
        Offset(math.min(x + 5, plot.right), at),
        paint,
      );
    }
  }

  void _text(
    Canvas canvas,
    String text,
    Offset at,
    Color color, {
    bool alignLeft = false,
    bool centered = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: AppText.caption.copyWith(color: color),
      ),
      textDirection: TextDirection.ltr,
      locale: locale,
    )..layout();
    final dx = alignLeft
        ? at.dx
        : centered
        ? at.dx - painter.width / 2
        : at.dx - painter.width;
    painter.paint(canvas, Offset(dx, at.dy - painter.height / 2));
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.weeks != weeks ||
      old.usual != usual ||
      old.palette != palette ||
      old.locale != locale ||
      old.ticks.join() != ticks.join();
}
