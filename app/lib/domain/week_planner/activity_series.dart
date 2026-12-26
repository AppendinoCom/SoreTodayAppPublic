import '../week_plan/calendar_day.dart';
import 'planned_session.dart';

/// A planned activity that repeats every week ("every Wednesday") is kept
/// as one template: the lifter's activity with a repeat
/// ([ActivityRepeat]) on the day it starts. Each week it falls on is an
/// occurrence: the template on that day, with the id
/// [occurrenceId] (`<template id>@<day>`). An occurrence needs no row
/// until the lifter changes it (skips it, moves it, starts it, says it is
/// done); then it is kept as a row of that id, which stands for the
/// occurrence from then on, so one week changes without breaking the
/// series.

/// The id of the occurrence of the series [templateId] on [day].
String occurrenceId(String templateId, CalendarDay day) =>
    '$templateId@${day.toIso()}';

/// The day [id] stands for when it is the id of an occurrence; `null`
/// otherwise.
CalendarDay? occurrenceDay(String id) {
  final at = id.lastIndexOf('@');
  return at < 0 ? null : CalendarDay.tryParse(id.substring(at + 1));
}

/// The occurrence of [template] on [day], as the template has it.
PlannedSession occurrenceOf(PlannedSession template, CalendarDay day) =>
    template.copyWith(
      id: occurrenceId(template.id, day),
      day: day,
      seriesId: template.id,
      activity: template.activity!.copyWith(noRepeat: true),
      generated: true,
    );

/// The days from [from] to [to] (both included) the series [template]
/// falls on: its weekday, from its own day up to its end.
Iterable<CalendarDay> seriesDays(
  PlannedSession template,
  CalendarDay from,
  CalendarDay to,
) sync* {
  final until = template.activity?.repeat?.until;
  final start = template.day;
  var day = from.isBefore(start) ? start : from;
  day = day.addDays((start.weekday - day.weekday + 7) % 7);
  for (; !day.isAfter(to); day = day.addDays(7)) {
    if (until != null && day.isAfter(until)) return;
    yield day;
  }
}

/// The items of the days from [from] to [to], series laid out.
///
/// [stored] are the rows of those days; [templates] every series
/// template; [changedIds] the ids of every occurrence kept as a row of
/// its own, wherever it was moved. Templates are not items themselves;
/// each week of a series without a row of its own is added as its
/// template has it ([occurrenceOf]).
List<PlannedSession> withSeries(
  List<PlannedSession> stored, {
  required List<PlannedSession> templates,
  required Set<String> changedIds,
  required CalendarDay from,
  required CalendarDay to,
}) => [
  for (final s in stored)
    if (!s.isSeries) s,
  for (final template in templates)
    for (final day in seriesDays(template, from, to))
      if (!changedIds.contains(occurrenceId(template.id, day)))
        occurrenceOf(template, day),
];

/// [template] ending before [day]: its occurrences from [day] on are
/// gone. `null` when none is left at all (it started on [day] or later).
PlannedSession? endedBefore(PlannedSession template, CalendarDay day) {
  if (!template.day.isBefore(day)) return null;
  final activity = template.activity!;
  return template.copyWith(
    activity: activity.copyWith(repeat: ActivityRepeat(until: day.addDays(-1))),
  );
}
