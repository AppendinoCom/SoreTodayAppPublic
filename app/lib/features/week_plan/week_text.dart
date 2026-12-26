import 'package:intl/intl.dart';

import '../../data/week_plan_providers.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_plan/week_plan.dart';
import '../../l10n/generated/app_localizations.dart';

/// A Monday to stand in for weekday names: 1 January 2024.
DateTime _weekdayDate(int weekday) => DateTime(2024, 1, weekday);

/// `Monday`, `pondelok`.
String weekdayName(AppLocalizations l10n, int weekday) =>
    DateFormat.EEEE(l10n.localeName).format(_weekdayDate(weekday));

/// The name of a weekday at the start of a line: `Monday`, `Pondelok`.
String weekdayTitle(AppLocalizations l10n, int weekday) =>
    toBeginningOfSentenceCase(weekdayName(l10n, weekday));

/// `Mon`, `po`, as short as the locale writes it.
String dayShortName(AppLocalizations l10n, int weekday) =>
    DateFormat.E(l10n.localeName).format(_weekdayDate(weekday));

/// What a day of the week holds: the routine's name or "Rest day".
String dayWorkoutName(AppLocalizations l10n, WeekState week, PlannedDay day) =>
    week.routineOf(day)?.name ?? l10n.weekRestDay;

/// Why a day reads differently from the plan, or `null` when it does not.
String? movedLabel(AppLocalizations l10n, PlannedDay day) {
  if (day.movedFrom case final CalendarDay from) {
    return l10n.weekMovedFrom(weekdayName(l10n, from.weekday));
  }
  if (day.movedTo case final CalendarDay to) {
    return l10n.weekMovedTo(weekdayName(l10n, to.weekday));
  }
  return null;
}
