import '../week_plan/calendar_day.dart';
import 'baseline.dart';
import 'load_points.dart';
import 'readiness.dart';
import 'sleep_day.dart';
import 'strain.dart';

/// Readiness of any day from what Sleep is calculated from ([sleep]: the
/// stored days, the check-ins, the goal) and the training log's [loads].
/// Each day is measured against the baselines of that day, so history
/// does not move when later nights come in.
class ReadinessHistory {
  ReadinessHistory({required this.sleep, required this.loads});

  final SleepInputs sleep;
  final Map<CalendarDay, DayLoad> loads;
  final _cache = <CalendarDay, Readiness?>{};

  /// The Sleep of [day], with its score.
  SleepDay sleepOn(CalendarDay day) => sleepDayOf(sleep, day);

  /// Readiness of the morning of [day]; `null` without one.
  Readiness? on(CalendarDay day) => _cache.putIfAbsent(day, () {
    final night = sleepOn(day);
    return readinessOf(
      day: sleep.days[day],
      baselines: baselinesOf(sleep.days.values, day),
      typed: typedBaselinesOf(sleep.checkIns.values, day),
      checkIn: sleep.checkIns[day],
      sleepScore: night.score,
      sleepMeasured: night.night is MeasuredNight,
      yesterdayStrain: dayStrainOf(loads, day.addDays(-1)).strain,
    );
  });

  /// The score of [day]; `null` without one.
  int? scoreOn(CalendarDay day) => on(day)?.score;

  /// The scores of the [count] days that end on [day], oldest first.
  List<int?> scoresUpTo(CalendarDay day, int count) => [
    for (var back = count - 1; back >= 0; back--) scoreOn(day.addDays(-back)),
  ];

  /// The bands of the [count] days before [day], yesterday first.
  List<ReadinessBand?> bandsBefore(CalendarDay day, int count) => [
    for (var back = 1; back <= count; back++) on(day.addDays(-back))?.band,
  ];
}
