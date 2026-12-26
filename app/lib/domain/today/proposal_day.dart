import '../week_plan/calendar_day.dart';

/// The day a proposal is for, said near its title so that it can never be
/// taken for today's when today is done: "Today", "Tomorrow · Thursday",
/// "Friday".
class ProposalDay {
  const ProposalDay({required this.today, required this.day});

  ProposalDay.today(this.today) : day = today;

  ProposalDay.tomorrow(this.today) : day = today.addDays(1);

  final CalendarDay today;
  final CalendarDay day;

  bool get isToday => day == today;

  bool get isTomorrow => today.daysUntil(day) == 1;

  int get daysAway => today.daysUntil(day);

  /// The moment a proposal for [day] is made for: now for today, else
  /// the morning of that day, so that recovery and the week's sets are
  /// read as they will be then.
  DateTime momentFor(DateTime now) => isToday ? now : day.at(8, 0);

  @override
  bool operator ==(Object other) =>
      other is ProposalDay && other.today == today && other.day == day;

  @override
  int get hashCode => Object.hash(today, day);
}
