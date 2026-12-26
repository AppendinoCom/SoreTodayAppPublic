import '../settings/wellness_prefs.dart';
import '../week_plan/calendar_day.dart';
import 'biomarker_trend.dart';
import 'readiness.dart';

/// One row of the Days list (docs/APP_FOCUS.md part 4, 9): a past day with
/// its Readiness, Sleep score and whether it was checked in.
class PastDay {
  const PastDay({
    required this.day,
    required this.checkedIn,
    this.readiness,
    this.sleep,
  });

  final CalendarDay day;
  final int? readiness;
  final int? sleep;
  final bool checkedIn;

  ReadinessBand? get band =>
      readiness == null ? null : readinessBandOf(readiness!);
}

/// The past days of [span] before [today], newest first, from the first
/// day with any data ([firstDay]; `null` gives none). A day in between
/// without data stays in the list: its check-in can still be filled in.
List<PastDay> pastDaysOf({
  required CalendarDay today,
  required TrendSpan span,
  required CalendarDay? firstDay,
  required int? Function(CalendarDay day) readinessOf,
  required int? Function(CalendarDay day) sleepOf,
  required bool Function(CalendarDay day) checkedIn,
}) {
  if (firstDay == null) return const [];
  final start = today.addDays(-span.days);
  final from = firstDay.isAfter(start) ? firstDay : start;
  return [
    for (
      var day = today.addDays(-1);
      !day.isBefore(from);
      day = day.addDays(-1)
    )
      PastDay(
        day: day,
        readiness: readinessOf(day),
        sleep: sleepOf(day),
        checkedIn: checkedIn(day),
      ),
  ];
}

/// The rows of the Wellness trends, in their order (part 4).
enum TrendRow {
  readiness,
  sleepScore,
  strain,
  sleepTiming,
  checkIn,
  biomarkers,
  body,
  trainingLoad,
  biologicalAge,
  days,
}

/// What exists to show, up to today, whatever the range.
class TrendData {
  const TrendData({
    this.readiness = false,
    this.sleepScore = false,
    this.strain = false,
    this.nights = false,
    this.checkIns = false,
    this.biomarkers = false,
    this.sessions = false,
    this.pastDays = false,
  });

  final bool readiness;
  final bool sleepScore;

  /// A day with load points.
  final bool strain;
  final bool nights;
  final bool checkIns;

  /// A biomarker tile other than body weight.
  final bool biomarkers;

  /// The training log has a session, imported or logged.
  final bool sessions;
  final bool pastDays;
}

/// The rows the trends show: each behind its switch in Profile → Wellness
/// and only once it has data. Body is always there (weight is wellness
/// data and has its own *Log weight*); with no health source and no
/// check-in that leaves Body and, with a training log, the load (part 7).
List<TrendRow> trendRowsOf(WellnessPrefs prefs, TrendData data) => [
  if (prefs.scores && data.readiness) TrendRow.readiness,
  if (prefs.scores && data.sleepScore) TrendRow.sleepScore,
  if (prefs.trainingLoadShown && data.strain) TrendRow.strain,
  if (prefs.sleepShown && data.nights) TrendRow.sleepTiming,
  if (prefs.checkInShown && data.checkIns) TrendRow.checkIn,
  if (prefs.biomarkersShown && data.biomarkers) TrendRow.biomarkers,
  TrendRow.body,
  if ((prefs.trainingLoadShown || prefs.muscleRecoveryShown) && data.sessions)
    TrendRow.trainingLoad,
  if (prefs.biologicalAgeShown && (data.nights || data.checkIns))
    TrendRow.biologicalAge,
  if (data.pastDays) TrendRow.days,
];
