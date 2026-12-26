import '../model/program.dart';
import 'week_schedule.dart';

/// How many days the weeks of a program train: the same number in most
/// programs, `5` to `6` where they differ.
class DayRange {
  const DayRange(this.fewest, [int? most]) : most = most ?? fewest;

  final int fewest;
  final int most;

  bool get isRange => fewest != most;

  @override
  bool operator ==(Object other) =>
      other is DayRange && other.fewest == fewest && other.most == most;

  @override
  int get hashCode => Object.hash(fewest, most);

  @override
  String toString() => isRange ? '$fewest-$most' : '$fewest';
}

/// The training days of a usual week of [program]: those with an exercise
/// in it. A week without any does not count.
DayRange trainingDaysOf(Program program) {
  final trained = _trainedByWeek(program);
  return _rangeOf([
    for (final week in _usualWeeks(program)) trained[week - 1].length,
  ]);
}

/// How many days a week [program] trains: the days of its schedule that
/// have an exercise, per seven days (a schedule may span two weeks), or
/// every training day of a week that has none on the schedule. A program
/// on a cycle of its own (see [cycleDaysOf]) trains more often when the
/// lifter goes by the cycle instead, so it has both numbers.
DayRange daysPerWeekOf(Program program) {
  final cycle = cycleDaysOf(program);
  final trained = _trainedByWeek(program);
  return _rangeOf([
    for (final week in _usualWeeks(program))
      ..._perWeek(trained[week - 1], scheduleOfWeek(program, week), cycle),
  ]);
}

/// The weeks the lifter has to find the days for, from 1. A deload week and
/// one that tests the maxima have fewer days and say nothing about the
/// others, so they are left out unless there is no other.
List<int> _usualWeeks(Program program) {
  if (program.weeks.isEmpty) return const [1];
  final usual = [
    for (final (index, week) in program.weeks.indexed)
      if (week.kind != WeekKind.deload && !isTestWeekLabel(week.label))
        index + 1,
  ];
  return usual.isEmpty
      ? [for (var week = 1; week <= program.weeks.length; week++) week]
      : usual;
}

List<int> _perWeek(Set<String> days, List<ScheduleEntry> schedule, int? cycle) {
  final scheduled = schedule.where((entry) => days.contains(entry.dayId));
  return [
    if (scheduled.isNotEmpty)
      (scheduled.length * DateTime.daysPerWeek / schedule.length).round()
    else if (cycle == null)
      days.length,
    if (cycle != null) (days.length * DateTime.daysPerWeek / cycle).round(),
  ];
}

/// How many calendar days one week of the plan takes where that is not
/// seven: its cycle is longer than a week, has its days of rest in it and
/// is trained whole every time, such as eight workouts in ten days. `null`
/// for a program whose weeks are calendar weeks.
int? cycleDaysOf(Program program) {
  final training = program.days.where((day) => !day.isRest).length;
  final isOwnCycle =
      program.days.length > DateTime.daysPerWeek &&
      training < program.days.length &&
      _trainedByWeek(program).every((days) => days.length == training);
  return isOwnCycle ? program.days.length : null;
}

/// The ids of the days trained in each week; one set for a program without
/// weeks.
List<Set<String>> _trainedByWeek(Program program) => [
  for (var week = 1; week <= program.weeks.length || week == 1; week++)
    {
      for (final day in program.days)
        if (day.slots.any((slot) => slot.isInWeek(week))) day.id,
    },
];

DayRange _rangeOf(List<int> counts) {
  final trained = [
    for (final count in counts)
      if (count > 0) count,
  ]..sort();
  return trained.isEmpty
      ? const DayRange(0)
      : DayRange(trained.first, trained.last);
}
