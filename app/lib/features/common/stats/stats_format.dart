import 'package:intl/intl.dart';

import '../../../domain/model/workout.dart';
import '../../../domain/settings/weight_unit.dart';
import '../../../domain/stats/periods.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../cardio_text.dart';
import '../formatting.dart';
import '../unit_text.dart';

/// A stored weight as the lifter reads it: `82,5 kg`.
String formatWeight(num kilograms, WeightUnit unit, String locale) =>
    '${formatNumber(unit.fromKg(kilograms), locale)} ${unit.shownIn(locale)}';

/// An estimated weight, such as a one-rep max: to one decimal, because
/// the second would promise more than an estimate knows.
String formatEstimate(num kilograms, WeightUnit unit, String locale) =>
    '${NumberFormat('#.#', locale).format(unit.fromKg(kilograms))} '
    '${unit.shownIn(locale)}';

/// A volume in whole units with thousands apart: `12 450 kg`.
String formatVolume(num kilograms, WeightUnit unit, String locale) =>
    '${NumberFormat('#,##0', locale).format(unit.fromKg(kilograms))} '
    '${unit.shownIn(locale)}';

/// `58 min`, `1 h 05 min`.
String formatDuration(AppLocalizations l10n, Duration duration) {
  final minutes = duration.inMinutes < 1 ? 1 : duration.inMinutes;
  return minutes < 60
      ? l10n.statMinutes(minutes)
      : l10n.statHoursMinutes(
          minutes ~/ 60,
          (minutes % 60).toString().padLeft(2, '0'),
        );
}

/// What was done in a set, in the lifter's unit: `82,5 kg × 8`,
/// `red × 15`, `12 reps`; a set logged by distance as its time and
/// distance in [distance]: `25:30 · 5,2 km`.
String formatSet(
  AppLocalizations l10n,
  LoggedSet set,
  WeightUnit unit, {
  DistanceUnit distance = DistanceUnit.km,
}) {
  if (set.meters != null) {
    return cardioDone(l10n, set.seconds, set.meters, distance);
  }
  final weight =
      set.weightText ??
      (set.weight == null
          ? null
          : formatWeight(set.weight!, unit, l10n.localeName));
  final reps = set.reps;
  if (weight == null) return reps == null ? '–' : l10n.statReps(reps);
  return reps == null ? weight : '$weight × $reps';
}

/// How long ago a day of the last week was, in words; nothing for an
/// older one.
String? recentDay(AppLocalizations l10n, DateTime moment, DateTime now) {
  final days = _calendarDays(dayOf(moment), dayOf(now));
  if (days <= 0) return l10n.statToday;
  if (days == 1) return l10n.statYesterday;
  return days < 7 ? l10n.statDaysAgo(days) : null;
}

/// How long ago a day was, in words for the last week, as a date after.
String relativeDay(AppLocalizations l10n, DateTime moment, DateTime now) {
  final recent = recentDay(l10n, moment, now);
  if (recent != null) return recent;
  final local = moment.toLocal();
  return local.year == now.toLocal().year
      ? DateFormat.MMMd(l10n.localeName).format(local)
      : DateFormat.yMMMd(l10n.localeName).format(local);
}

/// Whole calendar days from [from] to [to]; counted in UTC so that a
/// clock change in between does not lose one.
int _calendarDays(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// `Sat, 5 Dec 2026`.
String formatLongDay(DateTime moment, String locale) =>
    DateFormat.yMMMEd(locale).format(moment.toLocal());

/// `Cycle 2 · Week 3`.
String positionLabel(AppLocalizations l10n, ProgramPosition position) =>
    l10n.statCycleWeek(position.cycle, position.weekNumber);
