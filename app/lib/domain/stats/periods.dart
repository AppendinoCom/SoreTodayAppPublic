/// The lifter's calendar day a moment falls on, at midnight local time.
DateTime dayOf(DateTime moment) {
  final local = moment.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// The first day of the week [moment] falls in. [firstWeekday] is a
/// `DateTime.monday`...`DateTime.sunday`.
DateTime weekStartOf(DateTime moment, {int firstWeekday = DateTime.monday}) {
  final day = dayOf(moment);
  final back = (day.weekday - firstWeekday) % 7;
  return DateTime(day.year, day.month, day.day - back);
}

DateTime monthStartOf(DateTime moment) {
  final day = dayOf(moment);
  return DateTime(day.year, day.month);
}

/// The week start [weeks] weeks after [weekStart]; negative goes back.
/// Built from calendar fields, so a clock change does not shift it.
DateTime addWeeks(DateTime weekStart, int weeks) =>
    DateTime(weekStart.year, weekStart.month, weekStart.day + 7 * weeks);

/// Calendar days from [from] to [to], whatever clock change lies between;
/// negative when [to] comes first.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
