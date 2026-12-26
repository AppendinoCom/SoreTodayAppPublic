import 'dart:math' as math;

import '../week_plan/calendar_day.dart';
import 'load_points.dart';
import 'load_rules.dart';

/// Where the last 7 days stand against the usual week (docs/WELLNESS.md
/// §4.3).
enum LoadStatus { calibrating, below, steady, building, pushing, overreaching }

/// The last 7 days of training against the usual week.
class TrainingLoad {
  const TrainingLoad({
    required this.week,
    required this.usual,
    required this.status,
  });

  /// Load points of the last [loadWeekDays] days, today included, lifting
  /// and cardio apart.
  final DayLoad week;

  /// The usual week: the [usualLoadDays] days ÷ 6, or, for a younger log,
  /// the days there are ÷ 7.
  final double usual;
  final LoadStatus status;

  /// This week against the usual one; `null` without a usual week.
  double? get ratio => usual > 0 ? week.total / usual : null;
}

/// The status of [ratio], each band including its lower end.
LoadStatus loadStatusOf(double ratio) => switch (ratio) {
  < steadyFrom => LoadStatus.below,
  < buildingFrom => LoadStatus.steady,
  < pushingFrom => LoadStatus.building,
  < overreachingFrom => LoadStatus.pushing,
  _ => LoadStatus.overreaching,
};

/// The training load on [today] from the [loads] of the log, which began
/// on [logStart] (the first workout's day; `null` without one). It is
/// Calibrating with fewer than [minTrainingDaysForLoad] training days in
/// the [usualLoadDays], or a log younger than [minLogDaysForLoad] days.
TrainingLoad trainingLoadOf(
  Map<CalendarDay, DayLoad> loads,
  CalendarDay today, {
  required CalendarDay? logStart,
}) {
  var week = DayLoad.none;
  var total = 0.0;
  var trainingDays = 0;
  for (var back = 0; back < usualLoadDays; back++) {
    final load = loads[today.addDays(-back)] ?? DayLoad.none;
    if (back < loadWeekDays) week += load;
    total += load.total;
    if (load.isTraining) trainingDays++;
  }
  final logDays = logStart == null ? 0 : logStart.daysUntil(today) + 1;
  // A log younger than the six weeks: its own days make the usual week.
  final usual = logDays >= usualLoadDays
      ? total / (usualLoadDays / loadWeekDays)
      : total / (math.max(logDays, loadWeekDays) / loadWeekDays);
  final calibrating =
      trainingDays < minTrainingDaysForLoad ||
      logDays < minLogDaysForLoad ||
      usual <= 0;
  return TrainingLoad(
    week: week,
    usual: usual,
    status: calibrating
        ? LoadStatus.calibrating
        : loadStatusOf(week.total / usual),
  );
}

/// The load of the [loadChartWeeks] blocks of 7 days that end on [today],
/// oldest first: the bars of the 6-week chart.
List<DayLoad> weeklyLoadsOf(
  Map<CalendarDay, DayLoad> loads,
  CalendarDay today,
) => [
  for (var block = loadChartWeeks - 1; block >= 0; block--)
    [
      for (var day = 0; day < loadWeekDays; day++)
        loads[today.addDays(-block * loadWeekDays - day)] ?? DayLoad.none,
    ].fold(DayLoad.none, (sum, load) => sum + load),
];
