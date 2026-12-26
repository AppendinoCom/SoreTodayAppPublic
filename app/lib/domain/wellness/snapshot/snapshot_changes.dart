import 'package:collection/collection.dart';

import '../../week_plan/calendar_day.dart';
import 'snapshot_inputs.dart';

/// The first day whose numbers can differ between [before] and [after]: a
/// day's numbers read that day and the ones before it, never a later one.
/// `null` when nothing they are worked out from changed. A changed goal,
/// birth year or start of the log counts for every day, so it gives
/// [everything].
CalendarDay? firstChangedDay(
  SnapshotInputs before,
  SnapshotInputs after, {
  required CalendarDay everything,
}) {
  final was = before.history.sleep, now = after.history.sleep;
  if (was.goal != now.goal ||
      was.birthYear != now.birthYear ||
      before.logStart != after.logStart) {
    return everything;
  }
  final changed = [
    ..._changed(was.days, now.days, (day) => day.toJson()),
    ..._changed(was.checkIns, now.checkIns, (checkIn) => checkIn.toJson()),
    ..._changed(
      before.history.loads,
      after.history.loads,
      (load) => [load.lifting, load.cardio],
    ),
    ..._changed(before.sessions, after.sessions, _sessionsKey),
    ..._changed(before.trainingMinutes, after.trainingMinutes, (m) => m),
    if (!_samePlan(before.today, after.today) || before.zones != after.zones)
      ?after.today?.day,
  ];
  return changed.isEmpty
      ? null
      : changed.reduce((a, b) => a.isBefore(b) ? a : b);
}

Object _sessionsKey(List<SessionLoad> sessions) => [
  for (final session in sessions)
    [session.workout.id, session.hardSets, session.easySets, session.total],
];

bool _samePlan(TodayPlanned? a, TodayPlanned? b) =>
    a?.day == b?.day &&
    a?.expectedStrain == b?.expectedStrain &&
    a?.lifting == b?.lifting &&
    a?.cardio == b?.cardio &&
    a?.name == b?.name;

Iterable<CalendarDay> _changed<T>(
  Map<CalendarDay, T> before,
  Map<CalendarDay, T> after,
  Object? Function(T value) said,
) sync* {
  if (identical(before, after)) return;
  const same = DeepCollectionEquality();
  for (final day in {...before.keys, ...after.keys}) {
    final a = before[day], b = after[day];
    if (identical(a, b)) continue;
    if (a == null || b == null || !same.equals(said(a), said(b))) yield day;
  }
}
