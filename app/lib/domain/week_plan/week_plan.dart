import 'calendar_day.dart';

/// The lifter's standing week: which of their routines they train on which
/// weekday. A weekday that is not in it is a rest day.
class WeekPlan {
  const WeekPlan([this.routineByWeekday = const {}]);

  factory WeekPlan.fromJson(Map<String, Object?> json) => WeekPlan({
    for (final MapEntry(:key, :value) in json.entries)
      if (int.tryParse(key) case final weekday?
          when _isWeekday(weekday) && value is String)
        weekday: value,
  });

  /// Weekday (1 is Monday, 7 is Sunday) to the id of a routine.
  final Map<int, String> routineByWeekday;

  bool get isEmpty => routineByWeekday.isEmpty;

  /// How many days of the week have a workout.
  int get trainingDays => routineByWeekday.length;

  String? routineOn(int weekday) => routineByWeekday[weekday];

  /// With [routineId] on [weekday]; `null` makes it a rest day.
  WeekPlan withDay(int weekday, String? routineId) {
    assert(_isWeekday(weekday), 'weekday is 1 to 7');
    return WeekPlan({
      for (final entry in routineByWeekday.entries)
        if (entry.key != weekday) entry.key: entry.value,
      weekday: ?routineId,
    });
  }

  /// Only the days whose routine still exists; a deleted routine leaves a
  /// rest day behind.
  WeekPlan onlyRoutines(Set<String> routineIds) => WeekPlan({
    for (final entry in routineByWeekday.entries)
      if (routineIds.contains(entry.value)) entry.key: entry.value,
  });

  Map<String, Object?> toJson() => {
    for (final entry in routineByWeekday.entries) '${entry.key}': entry.value,
  };

  static bool _isWeekday(int value) => value >= 1 && value <= 7;
}

/// The workout of [from] trained on [to] instead, in the same week, without
/// touching the [WeekPlan]. When [to] has a workout of its own, the two
/// days trade. A move is over when its week is.
class DayMove {
  const DayMove({required this.from, required this.to, required this.movedAt});

  factory DayMove.fromJson(Map<String, Object?> json) => DayMove(
    from: CalendarDay.parse(json['from']! as String),
    to: CalendarDay.parse(json['to']! as String),
    movedAt: DateTime.parse(json['movedAt']! as String),
  );

  final CalendarDay from;
  final CalendarDay to;
  final DateTime movedAt;

  CalendarDay get weekStart => from.weekStart;

  Map<String, Object?> toJson() => {
    'from': from.toIso(),
    'to': to.toIso(),
    'movedAt': movedAt.toUtc().toIso8601String(),
  };
}

/// What a day of a week holds once its moves are applied.
class PlannedDay {
  const PlannedDay({
    required this.day,
    this.routineId,
    this.movedFrom,
    this.movedTo,
  });

  final CalendarDay day;

  /// The routine to train; `null` is a rest day.
  final String? routineId;

  /// The day whose workout was moved here.
  final CalendarDay? movedFrom;

  /// The day this day's own workout was moved to.
  final CalendarDay? movedTo;

  bool get isRest => routineId == null;

  bool get isMoved => movedFrom != null || movedTo != null;
}

/// The moves that still count on [today]: those of its week. Older ones
/// are over and can be forgotten.
List<DayMove> currentMoves(Iterable<DayMove> moves, CalendarDay today) => [
  for (final move in moves)
    if (move.from.isSameWeek(today) && move.to.isSameWeek(today)) move,
];

/// Whether the workout of [from] may go to [to] on [today]: within the
/// week of [today], not into the past and not onto itself.
bool canMove({
  required CalendarDay from,
  required CalendarDay to,
  required CalendarDay today,
}) =>
    from != to &&
    from.isSameWeek(today) &&
    to.isSameWeek(today) &&
    !to.isBefore(today);

/// The seven days of the week of [anyDay], Monday first, as [plan] has them
/// and [moves] changed them. Moves of other weeks are ignored; the moves of
/// the week apply in the order they were made.
List<PlannedDay> weekSchedule(
  WeekPlan plan,
  Iterable<DayMove> moves,
  CalendarDay anyDay,
) {
  final days = anyDay.week;
  final routines = [for (final day in days) plan.routineOn(day.weekday)];
  // Which day of the week the workout now on each day was planned for.
  final origins = [for (var index = 0; index < 7; index++) index];
  final ordered = [
    for (final move in moves)
      if (move.from.isSameWeek(anyDay) && move.to.isSameWeek(anyDay)) move,
  ]..sort((a, b) => a.movedAt.compareTo(b.movedAt));
  for (final move in ordered) {
    final from = move.from.weekday - 1, to = move.to.weekday - 1;
    final routine = routines[from], origin = origins[from];
    routines[from] = routines[to];
    origins[from] = origins[to];
    routines[to] = routine;
    origins[to] = origin;
  }
  return [
    for (var index = 0; index < 7; index++)
      PlannedDay(
        day: days[index],
        routineId: routines[index],
        movedFrom: origins[index] != index && routines[index] != null
            ? days[origins[index]]
            : null,
        movedTo: _movedTo(index, origins, routines, days),
      ),
  ];
}

/// Where the workout planned for [index] went, if it went anywhere.
CalendarDay? _movedTo(
  int index,
  List<int> origins,
  List<String?> routines,
  List<CalendarDay> days,
) {
  for (var other = 0; other < 7; other++) {
    if (other != index && origins[other] == index && routines[other] != null) {
      return days[other];
    }
  }
  return null;
}

/// What [day] holds under [plan] and [moves].
PlannedDay plannedDayOf(
  WeekPlan plan,
  Iterable<DayMove> moves,
  CalendarDay day,
) => weekSchedule(plan, moves, day)[day.weekday - 1];
