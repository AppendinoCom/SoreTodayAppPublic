import 'package:collection/collection.dart';

import '../week_plan/calendar_day.dart';
import 'planned_session.dart';

/// Whether a planned item may go to [to] on [today]: within the week, not
/// into the past and not onto its own day.
bool canMoveSession(
  PlannedSession session,
  CalendarDay to,
  CalendarDay today,
) =>
    !session.isRest &&
    session.day != to &&
    to.isSameWeek(session.day) &&
    !to.isBefore(today);

/// [week] with the item [id] moved to [to], after what that day has.
/// Unchanged when the move is not allowed ([canMoveSession]).
List<PlannedSession> moveSession(
  List<PlannedSession> week,
  String id,
  CalendarDay to,
  CalendarDay today,
) {
  final session = week.firstWhereOrNull((s) => s.id == id);
  if (session == null || !canMoveSession(session, to, today)) return week;
  final order = _nextOrder(week, to);
  return [
    for (final s in week)
      if (s.id == id) s.copyWith(day: to, order: order) else s,
  ];
}

/// [week] with what [a] and [b] hold traded, when both are today or
/// later in the same week.
List<PlannedSession> swapDays(
  List<PlannedSession> week,
  CalendarDay a,
  CalendarDay b,
  CalendarDay today,
) {
  if (a == b || !a.isSameWeek(b) || a.isBefore(today) || b.isBefore(today)) {
    return week;
  }
  return [
    for (final s in week)
      if (s.day == a)
        s.copyWith(day: b)
      else if (s.day == b)
        s.copyWith(day: a)
      else
        s,
  ];
}

/// [week] without the item [id].
List<PlannedSession> removeSession(List<PlannedSession> week, String id) => [
  for (final s in week)
    if (s.id != id) s,
];

/// [week] with [session] added after what its day has.
List<PlannedSession> addSession(
  List<PlannedSession> week,
  PlannedSession session,
) => [
  ...week,
  session.copyWith(
    order: _nextOrder(week, session.day),
    generated: session.generated,
  ),
];

/// [week] with its rest days set right: a day from [today] on with
/// nothing planned (and nothing done, see [busy]) gets a rest day made by
/// [restOn]; a day with something planned loses its rest day. Days before
/// [today] and rest days the lifter keeps are left as they are.
List<PlannedSession> withRestDays(
  List<PlannedSession> week, {
  required CalendarDay today,
  required Set<CalendarDay> busy,
  required PlannedSession Function(CalendarDay day) restOn,
}) {
  final planned = {
    for (final s in week)
      if (!s.isRest) s.day,
  };
  final kept = [
    for (final s in week)
      if (!s.isRest ||
          s.fixed ||
          s.day.isBefore(today) ||
          !planned.contains(s.day))
        s,
  ];
  final resting = {
    for (final s in kept)
      if (s.isRest) s.day,
  };
  return [
    ...kept,
    for (final day in today.week)
      if (!day.isBefore(today) &&
          !planned.contains(day) &&
          !resting.contains(day) &&
          !busy.contains(day))
        restOn(day),
  ].sorted(byDayAndOrder);
}

/// Day first, then the order within the day.
int byDayAndOrder(PlannedSession a, PlannedSession b) {
  final byDay = a.day.compareTo(b.day);
  return byDay != 0 ? byDay : a.order.compareTo(b.order);
}

/// The items of [day] in [week], in order.
List<PlannedSession> sessionsOn(List<PlannedSession> week, CalendarDay day) =>
    week.where((s) => s.day == day).sorted(byDayAndOrder);

int _nextOrder(List<PlannedSession> week, CalendarDay day) => week
    .where((s) => s.day == day && !s.isRest)
    .map((s) => s.order + 1)
    .fold(0, (a, b) => a > b ? a : b);
