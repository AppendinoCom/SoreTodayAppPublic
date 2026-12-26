import '../settings/wellness_prefs.dart';
import '../week_plan/calendar_day.dart';
import '../week_plan/workout_reminder.dart';

/// When the check-in reminder goes off (docs/APP_FOCUS.md decision 1), soonest
/// first: at the lifter's time on each of the next [days] days, today
/// included. `null` while it is not scheduled at all: Wellness is not
/// active in effect (Workouts focus with Wellness off), the daily
/// check-in is off, or the reminder itself is off.
///
/// One notification a day *while today's check-in is open*: today is left
/// out once its check-in is [answeredToday], put away with *Not today*,
/// or its time has passed. The app sets them again whenever a check-in is
/// saved, so tomorrow's is dropped the same way when answered early.
List<DateTime>? checkInReminderTimes(
  WellnessPrefs prefs, {
  required DateTime now,
  required bool answeredToday,
  int days = reminderDaysAhead,
}) {
  if (!prefs.active || !prefs.dailyCheckIn || !prefs.checkInReminder) {
    return null;
  }
  final today = CalendarDay.of(now);
  return reminderTimes(
    now: now,
    isPlanned: (_) => true,
    startedToday: answeredToday || prefs.checkInSkipped.contains(today.toIso()),
    minutesOfDay: prefs.checkInReminderMinutes,
    days: days,
  );
}
