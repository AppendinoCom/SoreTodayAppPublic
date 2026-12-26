import '../model/program.dart';

/// The part of [program]'s schedule that week [weekNumber] (1-based) uses.
///
/// A schedule may be longer than seven days for two reasons. A rotation
/// that fits no calendar week, such as a ten-day split, trains all of its
/// days in every week. Weeks that alternate between two splits each have
/// seven days of their own; seven days whose workouts are all in other
/// weeks are then nothing to this one. A week with none of its days on the
/// schedule has all of it.
List<ScheduleEntry> scheduleOfWeek(Program program, int weekNumber) {
  final schedule = program.schedule;
  if (schedule.length <= 7) return schedule;
  final all = <String>{}, trained = <String>{};
  for (final day in program.days) {
    if (day.isRest) continue;
    all.add(day.id);
    if (day.slots.any((slot) => slot.isInWeek(weekNumber))) trained.add(day.id);
  }
  if (!schedule.any((entry) => trained.contains(entry.dayId))) return schedule;
  return [
    for (var start = 0; start < schedule.length; start += 7)
      if (schedule.skip(start).take(7).toList() case final seven
          when seven.any((entry) => trained.contains(entry.dayId)) ||
              !seven.any((entry) => all.contains(entry.dayId)))
        ...seven,
  ];
}
