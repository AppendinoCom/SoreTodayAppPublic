import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/cardio/cardio_zone_stats.dart';
import 'zone_colors.dart';

/// Minutes in heart-rate zones per week, each bar stacked zone 1 at the
/// bottom to zone 5 at the top.
class ZoneWeekBars extends StatelessWidget {
  const ZoneWeekBars({required this.weeks, super.key});

  final List<ZoneWeek> weeks;

  static const _height = 120.0;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final totals = [
      for (final w in weeks) w.seconds.fold<int>(0, (a, b) => a + b),
    ];
    final top = totals.fold<int>(1, (a, b) => a > b ? a : b);
    return Column(
      children: [
        SizedBox(
          height: _height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final w in weeks)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        for (var zone = 5; zone >= 1; zone--)
                          if (w.seconds[zone - 1] > 0)
                            Container(
                              height: _height * w.seconds[zone - 1] / top,
                              color: zoneColor(zone),
                            ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final w in weeks)
              Expanded(
                child: Text(
                  '${w.weekStart.day}.${w.weekStart.month}.',
                  textAlign: TextAlign.center,
                  style: AppText.secondary.copyWith(color: c.mu, fontSize: 10),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var zone = 1; zone <= 5; zone++) ...[
              Container(width: 10, height: 10, color: zoneColor(zone)),
              Padding(
                padding: const EdgeInsets.only(left: 3, right: 10),
                child: Text('Z$zone', style: AppText.secondary),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
