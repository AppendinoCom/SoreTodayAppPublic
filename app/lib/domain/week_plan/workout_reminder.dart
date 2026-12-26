import 'calendar_day.dart';
import 'week_plan.dart';

/// When the workout reminder goes off by default: 18:00.
const defaultReminderMinutes = 18 * 60;

/// How many days ahead reminders are set; the app sets them again each
/// time it is opened or the plan changes.
const reminderDaysAhead = 7;

/// Which days have a workout planned: those of the program's schedule while
/// one is followed (`RunCalendar.plannedDays`), the lifter's own week plan
/// otherwise.
typedef IsPlanned = bool Function(CalendarDay day);

/// Days with a workout under the lifter's [plan] and this week's [moves].
IsPlanned weekPlanPlan(WeekPlan plan, List<DayMove> moves) =>
    (day) => !plannedDayOf(plan, moves, day).isRest;

/// The moments to remind the lifter, soonest first: [minutesOfDay] after
/// midnight on each of the next [days] days (today included) with a
/// workout planned. Today is left out once a workout was started on it or
/// the time has passed.
List<DateTime> reminderTimes({
  required DateTime now,
  required IsPlanned isPlanned,
  required bool startedToday,
  int minutesOfDay = defaultReminderMinutes,
  int days = reminderDaysAhead,
}) {
  final today = CalendarDay.of(now);
  final hour = minutesOfDay ~/ 60, minute = minutesOfDay % 60;
  return [
    for (var offset = 0; offset < days; offset++)
      if (today.addDays(offset) case final day when isPlanned(day))
        if (offset > 0 || (!startedToday && day.at(hour, minute).isAfter(now)))
          day.at(hour, minute),
  ];
}
