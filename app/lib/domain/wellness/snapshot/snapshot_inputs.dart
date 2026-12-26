import '../../cardio/heart_zones.dart';
import '../../week_plan/calendar_day.dart';
import '../load_points.dart';
import '../readiness_day.dart';

export '../load_points.dart' show SessionLoad;

/// What is still planned today, as the snapshot counts it: the app's own
/// view of the plan, which only the day itself has.
class TodayPlanned {
  const TodayPlanned({
    required this.day,
    this.expectedStrain,
    this.lifting = false,
    this.cardio = false,
    this.name,
  });

  final CalendarDay day;

  /// The day's Strain once the plan is done; `null` with nothing planned.
  final double? expectedStrain;
  final bool lifting;
  final bool cardio;

  /// The session the line of advice names, lifting first.
  final String? name;
}

/// Everything the numbers of a day are worked out from, the same the
/// Wellness screens read.
class SnapshotInputs {
  const SnapshotInputs({
    required this.history,
    this.sessions = const {},
    this.trainingMinutes = const {},
    this.logStart,
    this.today,
    this.zones,
  });

  final ReadinessHistory history;

  /// The workouts of a day in load points, earliest first.
  final Map<CalendarDay, List<SessionLoad>> sessions;

  /// The minutes of training logged on a day.
  final Map<CalendarDay, double> trainingMinutes;

  /// The day of the first workout of the log.
  final CalendarDay? logStart;
  final TodayPlanned? today;

  /// The automatic heart-rate zones as they stand now, for today alone.
  final AutomaticZones? zones;

  /// The first day there is anything of: a workout, a night or a check-in.
  CalendarDay? get firstDay {
    CalendarDay? first = logStart;
    for (final day in history.sleep.days.keys.followedBy(
      history.sleep.checkIns.keys,
    )) {
      if (first == null || day.isBefore(first)) first = day;
    }
    return first;
  }

  /// The automatic zones of [day]: only today's are the ones in use.
  AutomaticZones? zonesOn(CalendarDay day) => today?.day == day ? zones : null;

  /// The plan of [day]: only today has one still to do.
  TodayPlanned? plannedOn(CalendarDay day) => today?.day == day ? today : null;
}

/// [value] with at most three decimals, whole numbers as such: short in
/// the document, and exact enough that rounding it for show gives what
/// rounding the number itself does.
num brief(double value) {
  final rounded = (value * 1000).round() / 1000;
  return rounded == rounded.roundToDouble() ? rounded.round() : rounded;
}

/// A range as the document holds it; nothing without one.
Map<String, Object?> rangeEntries(({double low, double high})? range) => {
  if (range != null) 'low': brief(range.low),
  if (range != null) 'high': brief(range.high),
};
