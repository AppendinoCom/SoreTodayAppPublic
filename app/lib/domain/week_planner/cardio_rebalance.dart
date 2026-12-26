import 'dart:math' as math;

import '../cardio/after_lifting.dart';
import '../cardio/cardio_shape.dart';
import '../week_plan/calendar_day.dart';
import 'cardio_distribution.dart';
import 'planned_session.dart';

/// An accepted [week] with its cardio planned again around what really
/// happened: minutes a skipped, missed or shortened piece of cardio did
/// not give (a block after lifting left out, a session missed) go onto
/// the cardio still to come, so the week still reaches [target].
///
/// What is still to come: cardio the app planned (not the lifter's own)
/// from [today] on that is not done ([isDone]) and not gone ([isGone]: a
/// block whose lifting is done without it). Sessions of their own take
/// the minutes first, each up to [standaloneStretch] of [sessionMinutes]
/// (at most [standaloneRange]); then blocks after lifting, up to
/// [afterLiftingRange] ([legDayBlockMinutes] on a leg day). What still
/// does not fit stays missing: the week's totals show it.
List<PlannedSession> rebalanceCardio(
  List<PlannedSession> week, {
  required CalendarDay today,
  required int target,
  required int doneMinutes,
  required int sessionMinutes,
  required bool Function(PlannedSession) isDone,
  bool Function(PlannedSession)? isGone,
}) {
  bool ahead(PlannedSession s) =>
      s.kind == PlannedKind.cardio &&
      !s.day.isBefore(today) &&
      !s.isSkipped &&
      !isDone(s) &&
      !(isGone?.call(s) ?? false);
  final planned = week
      .where(ahead)
      .fold(0, (sum, s) => sum + plannedMinutesOf(s));
  var short = target - doneMinutes - planned;
  if (short <= 0) return week;
  final legDays = {
    for (final s in week)
      if (s.kind == PlannedKind.strength && s.isLegHeavy) s.day,
  };
  int capOf(PlannedSession s) => s.isAfterLifting
      ? (legDays.contains(s.day) ? legDayBlockMinutes : afterLiftingRange.max)
      : math.min(
          standaloneRange.max,
          (sessionMinutes * standaloneStretch).round(),
        );
  final result = [...week];
  // A session built from blocks is as long as its blocks.
  bool stretches(PlannedSession s) =>
      ahead(s) && !s.fixed && s.cardio?.built == null;
  final order = [
    for (final (i, s) in week.indexed)
      if (stretches(s) && !s.isAfterLifting) i,
    for (final (i, s) in week.indexed)
      if (stretches(s) && s.isAfterLifting) i,
  ];
  for (final i in order) {
    if (short <= 0) break;
    final item = result[i];
    final minutes = item.minutes ?? 0;
    final more = math.min(capOf(item) - minutes, short);
    if (more <= 0) continue;
    result[i] = item.copyWith(minutes: minutes + more);
    short -= more;
  }
  return result;
}
