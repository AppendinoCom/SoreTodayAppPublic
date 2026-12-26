import '../week_plan/calendar_day.dart';
import 'sleep_bedtime.dart';
import 'sleep_day.dart';
import 'sleep_rules.dart';

/// Tonight's bedtime on Today in Wellness focus (docs/APP_FOCUS.md 3.2,
/// item 3): the sleep needed for the night after today (docs/WELLNESS.md
/// §2.2), the debt going into it and, from the usual wake time, when to
/// be in bed.
class Tonight {
  const Tonight({
    required this.neededMinutes,
    required this.debtMinutes,
    this.bedtimeMinute,
  });

  /// Sleep needed tonight, minutes.
  final int neededMinutes;

  /// The sleep debt of the last nights, whole minutes (0 without one).
  final int debtMinutes;

  /// When to be in bed, minutes after midnight on the wall clock; `null`
  /// without a usual wake time.
  final int? bedtimeMinute;
}

/// The bedtime is shown to the nearest five minutes: "10:50 pm".
const tonightBedtimeStep = 5;

/// The usual wake time of the nights that ended on [day] and the six
/// before it, minutes after midnight; `null` with fewer than
/// [SleepRules.bedtimeMinimumNights] nights (the bedtime's rule, §2.1).
int? usualWakeTime(SleepInputs inputs, CalendarDay day) => usualBedtime([
  for (var i = 0; i < SleepRules.bedtimeWindowNights; i++)
    ?inputs.nightOf(day.addDays(-i))?.wakeMinute,
]);

/// Tonight for [today]: sleep needed for the night after it, the debt of
/// the nights up to it, and the usual wake time less what is needed.
Tonight tonightOf(SleepInputs inputs, CalendarDay today) {
  final needed = inputs.neededAfter(today).minutes;
  final wake = usualWakeTime(inputs, today);
  return Tonight(
    neededMinutes: needed,
    debtMinutes: inputs.bankOn(today).debt.round(),
    bedtimeMinute: wake == null ? null : bedtimeFor(wake, needed),
  );
}

/// In bed by: [wakeMinute] less [neededMinutes], round the clock, to the
/// nearest [tonightBedtimeStep] minutes.
int bedtimeFor(int wakeMinute, int neededMinutes) {
  const day = 24 * 60;
  final exact = (wakeMinute - neededMinutes) % day;
  final rounded =
      (exact / tonightBedtimeStep).round() * tonightBedtimeStep % day;
  return rounded;
}
