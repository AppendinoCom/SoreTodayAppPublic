import 'biomarker_trend.dart';
import 'biomarkers.dart' show meanOf;
import 'sleep_bedtime.dart';
import 'sleep_day.dart';
import 'wellness_trends.dart';
import '../week_plan/calendar_day.dart';

/// One night of the Sleep timing chart: from falling asleep to waking, on
/// the wall clock.
class NightTiming {
  const NightTiming({
    required this.day,
    required this.bedtime,
    required this.wake,
    required this.asleep,
  });

  /// The day the night ended on.
  final CalendarDay day;

  /// Minutes after midnight.
  final int bedtime;
  final int wake;

  /// Minutes asleep.
  final int asleep;
}

/// Sleep over a range on the Wellness trends (docs/APP_FOCUS.md part 4,
/// 3): the nights, the average asleep against the average needed, how far
/// bedtime and wake time stray from their usual, and the sleep bank on the
/// last day.
class SleepTiming {
  const SleepTiming({
    required this.nights,
    required this.bank,
    this.averageAsleep,
    this.averageNeeded,
    this.bedtimeSpread,
    this.wakeSpread,
  });

  /// Oldest first, nights without data left out.
  final List<NightTiming> nights;

  /// Minutes; `null` without a night in the range.
  final int? averageAsleep;
  final int? averageNeeded;

  /// The mean distance, in minutes, of each bedtime (wake time) from their
  /// mean on the clock face; `null` with fewer than
  /// [TrendRules.spreadMinimum] nights.
  final int? bedtimeSpread;
  final int? wakeSpread;

  /// The bank of the seven nights up to the last day.
  final SleepBank bank;
}

/// Sleep of the nights of [span] ending on [on], from [inputs].
SleepTiming sleepTimingOf(SleepInputs inputs, CalendarDay on, TrendSpan span) {
  final nights = <NightTiming>[];
  final needed = <double>[];
  for (var back = span.days - 1; back >= 0; back--) {
    final day = on.addDays(-back);
    final night = inputs.nightOf(day);
    if (night == null) continue;
    nights.add(
      NightTiming(
        day: day,
        bedtime: night.bedtimeMinute,
        wake: night.wakeMinute,
        asleep: night.asleepMinutes,
      ),
    );
    needed.add(inputs.neededAfter(day.addDays(-1)).exact);
  }
  return SleepTiming(
    nights: nights,
    bank: inputs.bankOn(on),
    averageAsleep: meanOf([for (final n in nights) n.asleep.toDouble()])
        ?.round(),
    averageNeeded: meanOf(needed)?.round(),
    bedtimeSpread: clockSpread([for (final n in nights) n.bedtime]),
    wakeSpread: clockSpread([for (final n in nights) n.wake]),
  );
}

/// How far [times] (minutes after midnight) stray from their mean on the
/// clock face, the mean distance in minutes; `null` with fewer than
/// [TrendRules.spreadMinimum] or without a mean.
int? clockSpread(List<int> times) {
  if (times.length < TrendRules.spreadMinimum) return null;
  final usual = usualBedtime(times);
  if (usual == null) return null;
  return meanOf([for (final t in times) clockDeviation(t, usual).toDouble()])!
      .round();
}
