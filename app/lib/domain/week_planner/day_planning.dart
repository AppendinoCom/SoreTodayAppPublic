import '../week_plan/calendar_day.dart';

/// What tapping a day of the week offers for planning it.
///
/// A day from today on is planned on that day. A day already gone cannot
/// be planned any more; it shows what was done, and planning goes to the
/// next day of the same weekday from today ([nextOccurrence]), where the
/// lifter can make it every week from then on.
sealed class DayPlanning {
  const DayPlanning();

  /// The day new plans go on.
  CalendarDay get target;
}

/// The day itself is planned.
class PlanThisDay extends DayPlanning {
  const PlanThisDay(this.target);

  @override
  final CalendarDay target;
}

/// The day is gone: plans go on the next one of its weekday.
class PlanNextOfWeekday extends DayPlanning {
  const PlanNextOfWeekday({required this.past, required this.target});

  /// The day tapped.
  final CalendarDay past;

  @override
  final CalendarDay target;
}

/// What planning [day] means when it is [today].
DayPlanning planningFor(CalendarDay day, CalendarDay today) =>
    day.isBefore(today)
    ? PlanNextOfWeekday(past: day, target: nextOccurrence(day, today))
    : PlanThisDay(day);

/// The first day from [today] on, today included, on the weekday of [day].
CalendarDay nextOccurrence(CalendarDay day, CalendarDay today) =>
    today.addDays((day.weekday - today.weekday + 7) % 7);

/// Where a week stands from [today]'s.
enum WeekPosition {
  last,
  current,
  next,

  /// Further back or ahead: named by its dates.
  other;

  /// The position of the week of [day] from the week of [today].
  static WeekPosition of(CalendarDay day, CalendarDay today) =>
      switch (today.weekStart.daysUntil(day.weekStart) ~/ 7) {
        -1 => last,
        0 => current,
        1 => next,
        _ => other,
      };
}

/// The Monday of the week [offset] weeks from [today]'s (0 this week).
CalendarDay weekAt(CalendarDay today, int offset) =>
    today.weekStart.addDays(7 * offset);

/// The days an activity can be planned on when the sheet opens on
/// [initial]: today and the [ahead] days after it, or, for a day further
/// out, the days of its week from today on.
List<CalendarDay> plannableDays(
  CalendarDay today,
  CalendarDay initial, {
  int ahead = 7,
}) {
  if (!initial.isAfter(today.addDays(ahead))) {
    return [for (var i = 0; i <= ahead; i++) today.addDays(i)];
  }
  return [
    for (final day in initial.week)
      if (!day.isBefore(today)) day,
  ];
}
