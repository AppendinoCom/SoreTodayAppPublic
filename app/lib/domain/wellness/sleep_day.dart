import '../week_plan/calendar_day.dart';
import 'check_in.dart';
import 'logged_sleep.dart';
import 'sleep_bedtime.dart';
import 'sleep_need.dart';
import 'sleep_rules.dart';
import 'sleep_score.dart';
import 'wellness_day.dart';

export 'logged_sleep.dart';
export 'sleep_need.dart';
export 'sleep_score.dart';

/// The night that ended on a day: measured by the health store, or logged
/// in the check-in when the store has none (docs/WELLNESS.md §2.5).
sealed class SleepNight {
  const SleepNight();

  /// Minutes asleep.
  int get asleepMinutes;

  /// The first asleep moment on the wall clock, minutes after midnight.
  int get bedtimeMinute;

  /// The last asleep moment (measured) or the wake time (logged) on the
  /// wall clock, minutes after midnight.
  int get wakeMinute;
}

/// A night the health store recorded.
class MeasuredNight extends SleepNight {
  const MeasuredNight(this.sleep);

  final NightSleep sleep;

  @override
  int get asleepMinutes => sleep.asleepMinutes;

  @override
  int get bedtimeMinute => minuteOfDay(sleep.asleepFrom);

  @override
  int get wakeMinute => minuteOfDay(sleep.asleepTo);
}

/// A night typed in the check-in: in bed from [bedtime] to [wakeTime].
class LoggedNight extends SleepNight {
  const LoggedNight({
    required this.bedtime,
    required this.wakeTime,
    this.quality,
  });

  final ClockTime bedtime;
  final ClockTime wakeTime;

  /// 1 … 5; without it the night counts for the bank but has no score.
  final int? quality;

  @override
  int get asleepMinutes => loggedAsleep(nightMinutes(bedtime, wakeTime));

  @override
  int get bedtimeMinute => bedtime.minutes;

  @override
  int get wakeMinute => wakeTime.minutes;
}

/// The night of a day from what the store said ([day]) and the check-in:
/// a measured night always wins; `null` without either.
SleepNight? sleepNightOf(WellnessDay? day, CheckIn? checkIn) {
  final sleep = day?.sleep;
  if (sleep != null) return MeasuredNight(sleep);
  if (checkIn != null && checkIn.hasNight) {
    return LoggedNight(
      bedtime: checkIn.bedtime!,
      wakeTime: checkIn.wakeTime!,
      quality: checkIn.sleepQuality,
    );
  }
  return null;
}

/// Everything Sleep needs, from the stored days, the check-ins, the
/// training log and the settings.
class SleepInputs {
  const SleepInputs({
    required this.days,
    required this.checkIns,
    required this.loadPoints,
    required this.goal,
    this.birthYear,
  });

  final Map<CalendarDay, WellnessDay> days;
  final Map<CalendarDay, CheckIn> checkIns;

  /// A day's load points (§4.1), 0 for a day without training.
  final double Function(CalendarDay day) loadPoints;

  /// `sleepGoalMinutes`.
  final int goal;
  final int? birthYear;

  SleepNight? nightOf(CalendarDay day) =>
      sleepNightOf(days[day], checkIns[day]);

  /// Minutes asleep and napped for the bank; `null` without a night.
  int? sleptOn(CalendarDay day) {
    final night = nightOf(day);
    if (night == null) return null;
    return night.asleepMinutes + (days[day]?.naps ?? 0);
  }

  /// The bank of the nights that ended on [day] and the six before it.
  SleepBank bankOn(CalendarDay day) => sleepBankOf([
    for (var i = 0; i < SleepRules.bankWeights.length; i++)
      sleptOn(day.addDays(-i)),
  ], goal);

  /// Sleep needed for the night after [day]: its training, and the debt
  /// of the nights up to it.
  SleepNeeded neededAfter(CalendarDay day) => SleepNeeded(
    goal: goal,
    loadPoints: loadPoints(day),
    debt: bankOn(day).debt,
  );

  /// The usual bedtime going into the night that ended on [day], from the
  /// seven nights before it.
  int? usualBedtimeBefore(CalendarDay day) => usualBedtime([
    for (var i = 1; i <= SleepRules.bedtimeWindowNights; i++)
      ?nightOf(day.addDays(-i))?.bedtimeMinute,
  ]);
}

/// Sleep for one day: its night and score, what the night was measured
/// against, and what tonight needs.
class SleepDay {
  const SleepDay({
    required this.day,
    required this.night,
    required this.needed,
    required this.usualBedtime,
    required this.bank,
    required this.tonight,
    this.age,
    this.measured,
    this.logged,
  });

  final CalendarDay day;
  final SleepNight? night;

  /// Sleep needed as it stood before the night (§2.1).
  final SleepNeeded needed;

  /// The usual bedtime before the night, minutes after midnight.
  final int? usualBedtime;

  /// The bank of the 7 nights that ended on [day].
  final SleepBank bank;

  /// Sleep needed for the night after [day].
  final SleepNeeded tonight;

  /// The lifter's age that year; `null` without a birth year.
  final int? age;

  /// The deep sleep that earns every point, in minutes.
  double get deepTarget => deepTargetShare(age) * needed.minutes;

  /// The REM sleep that earns every point, in minutes.
  double get remTarget => SleepRules.remShare * needed.minutes;

  /// The score of a measured night, or of a logged one.
  final SleepScore? measured;
  final LoggedSleepScore? logged;

  /// The Sleep score; `null` without a night to score.
  int? get score => measured?.score ?? logged?.score;

  SleepBand? get band => score == null ? null : sleepBandOf(score!);

  /// Minutes between the night's bedtime and the usual one.
  int? get bedtimeDeviation {
    final night = this.night;
    final usual = usualBedtime;
    if (night == null || usual == null) return null;
    return clockDeviation(night.bedtimeMinute, usual);
  }
}

/// Sleep for [day] from [inputs].
SleepDay sleepDayOf(SleepInputs inputs, CalendarDay day) {
  final night = inputs.nightOf(day);
  final needed = inputs.neededAfter(day.addDays(-1));
  final usual = inputs.usualBedtimeBefore(day);
  final deviation = night == null || usual == null
      ? null
      : clockDeviation(night.bedtimeMinute, usual);
  final stored = inputs.days[day];
  final birthYear = inputs.birthYear;
  final age = birthYear == null ? null : day.year - birthYear;
  return SleepDay(
    age: age,
    day: day,
    night: night,
    needed: needed,
    usualBedtime: usual,
    bank: inputs.bankOn(day),
    tonight: inputs.neededAfter(day),
    measured: switch (night) {
      MeasuredNight(:final sleep) => measuredSleepScore(
        night: sleep,
        needed: needed.minutes,
        age: age,
        dayHr: stored?.dayHr,
        nightHr: stored?.nightHr,
        bedtimeDeviation: deviation,
      ),
      _ => null,
    },
    logged: switch (night) {
      LoggedNight(:final quality?) => loggedSleepScore(
        asleep: night.asleepMinutes,
        needed: needed.minutes,
        quality: quality,
        deviation: deviation,
      ),
      _ => null,
    },
  );
}
