import 'package:intl/intl.dart';

import '../../domain/today/spot_name.dart';
import '../../domain/today/today_outlook.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/formatting.dart';
import '../program/program.dart';
import '../week_planner/week_planner.dart';

/// "Week 3 · Day 2 · Upper", a routine's name or the planned item's title.
/// The day is said once, also when its name starts with it ("Day 2:
/// Upper").
String upcomingTitle(AppLocalizations l10n, Upcoming u) {
  final spot = u.spot;
  if (spot != null) {
    final day = spot.dayNumber, week = spot.week;
    if (day == null) return l10n.plan(spot.dayName);
    return spotTitle(
      l10n,
      day: day,
      name: spot.dayName,
      week: week,
      unit: planUnit(isCycle: spot.isCycle),
    );
  }
  final planned = u.planned;
  if (planned != null) return plannedTitle(l10n, planned);
  return l10n.routineName(u.title ?? l10n.tsWorkout);
}

/// "Week 3 · Day 2 · Upper" or, without [week], "Day 2 · Upper": the day
/// said once, also when [name] starts with it ("Day 2: Upper"). [unit] is
/// what the plan calls its weeks (see [planUnitOf]). [name] is as stored.
String spotTitle(
  AppLocalizations l10n, {
  required int day,
  required String name,
  int? week,
  String unit = 'week',
}) {
  final rest = _afterDayNumber(l10n, name, day);
  return switch ((week, rest.isEmpty)) {
    (null, true) => l10n.tsSpotDayOnly(day),
    (null, false) => l10n.tsSpotNoWeek(day, rest),
    (final week?, true) => l10n.tsSpotNoName(unit, week, day),
    (final week?, false) => l10n.tsSpot(unit, week, day, rest),
  };
}

/// What a day is called after its number, in the app's language. The number
/// is looked for in the stored English name; the translations have a colon
/// after theirs.
String _afterDayNumber(AppLocalizations l10n, String name, int day) {
  final rest = nameAfterDayNumber(name, day), shown = l10n.plan(name);
  if (rest.isEmpty || shown == name) return rest;
  final colon = rest == name ? -1 : shown.indexOf(RegExp('[:：]'));
  return shown.substring(colon + 1).trim();
}

/// The name alone: "Upper", "Push A", "Easy run".
String upcomingName(AppLocalizations l10n, Upcoming u) =>
    switch ((u.spot, u.planned)) {
      (final spot?, _) => l10n.plan(spot.dayName),
      (_, final planned?) => plannedTitle(l10n, planned),
      _ => l10n.routineName(u.title ?? l10n.tsWorkout),
    };

/// "Tomorrow · Thursday", "Friday · in 2 days" or "Next in your program".
String nextWhenText(AppLocalizations l10n, NextUp next) {
  final day = next.session.day;
  if (day == null) return l10n.tsInSequence;
  return whenText(l10n, next.today, day);
}

/// "Tomorrow · Thursday" or "Friday · in 2 days".
String whenText(AppLocalizations l10n, CalendarDay today, CalendarDay day) {
  final days = today.daysUntil(day);
  final weekday =
      (days > 6
              ? weekdayFormat(l10n.localeName)
              : DateFormat.EEEE(l10n.localeName))
          .format(day.at(12, 0));
  return days == 1 ? l10n.tsTomorrow(weekday) : l10n.tsInDays(weekday, days);
}

/// A workout's name as Today says it: `Workout` when it has none.
String sessionName(AppLocalizations l10n, String title) =>
    l10n.routineName(title.isEmpty ? l10n.tsWorkout : title);
