import 'dart:math' as math;

import '../week_plan/calendar_day.dart';
import 'load_points.dart';
import 'load_rules.dart';

/// How much training a day took, 0 to 100, for [load] points on [scale]
/// (docs/WELLNESS.md §4.2): `100 × (1 − e^(−load / scale))`. Each further
/// point adds less; the number nears 100 and never passes it.
double strainOf(double load, double scale) =>
    load <= 0 ? 0 : 100 * (1 - math.exp(-load / scale));

/// The personal scale from the loads of the training days of the window:
/// their median ÷ [usualDayShare], held within [minStrainScale] …
/// [maxStrainScale]; [defaultStrainScale] with fewer than
/// [minTrainingDaysForScale] training days. `null` usual day then.
({double scale, double? usualDay}) strainScaleOf(Iterable<double> loads) {
  final training = [
    for (final load in loads)
      if (load > 0) load,
  ]..sort();
  if (training.length < minTrainingDaysForScale) {
    return (scale: defaultStrainScale, usualDay: null);
  }
  final middle = training.length ~/ 2;
  final usual = training.length.isOdd
      ? training[middle]
      : (training[middle - 1] + training[middle]) / 2;
  return (
    scale: (usual / usualDayShare).clamp(minStrainScale, maxStrainScale),
    usualDay: usual,
  );
}

/// The Strain of one day and what it is made of.
class DayStrain {
  const DayStrain({
    required this.day,
    required this.load,
    required this.scale,
    this.usualDay,
  });

  final CalendarDay day;
  final DayLoad load;

  /// The scale of the day and the usual training day it comes from;
  /// `null` while there are too few training days for one.
  final double scale;
  final double? usualDay;

  double get strain => strainOf(load.total, scale);

  /// The Strain as shown: a whole number.
  int get shown => strain.round();

  /// What the usual training day reads on this day's scale, shown as a
  /// whole number: 60, unless the scale is held at [minStrainScale] or
  /// [maxStrainScale] (docs/WELLNESS.md §4.2). `null` without a usual day.
  int? get usualDayReads {
    final usual = usualDay;
    return usual == null ? null : strainOf(usual, scale).round();
  }
}

/// The Strain of [day] from the [loads] of the log. The scale comes from
/// the [strainScaleDays] days that end on [day], so a day's scale is fixed
/// once it ends and history does not move.
DayStrain dayStrainOf(Map<CalendarDay, DayLoad> loads, CalendarDay day) {
  final window = [
    for (var back = 0; back < strainScaleDays; back++)
      loads[day.addDays(-back)]?.total ?? 0,
  ];
  final scale = strainScaleOf(window);
  return DayStrain(
    day: day,
    load: loads[day] ?? DayLoad.none,
    scale: scale.scale,
    usualDay: scale.usualDay,
  );
}
