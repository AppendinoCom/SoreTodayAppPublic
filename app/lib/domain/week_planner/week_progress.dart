import '../cardio/cardio_modality.dart';
import '../week_plan/calendar_day.dart';
import 'planned_session.dart';
import 'week_actuals.dart';

/// Where a planned item stands.
enum PlannedStatus {
  /// A workout of its kind was done on its day, or started from it.
  done,

  /// Its day is over and nothing of its kind was done.
  missed,

  /// It is today's and not done yet.
  today,

  /// Its day is still to come.
  upcoming,

  /// The lifter said they will not do it.
  skipped,
}

/// Where [session] stands on [today], by what was done on its day
/// ([actual]) and the workouts [startedIds] that exist.
PlannedStatus statusOf(
  PlannedSession session, {
  required CalendarDay today,
  DayActual? actual,
  Set<String> startedIds = const {},
}) {
  final linked = session.workoutId;
  if (linked != null && startedIds.contains(linked)) return PlannedStatus.done;
  if (session.isSkipped) return PlannedStatus.skipped;
  if (session.activity?.done ?? false) return PlannedStatus.done;
  final activity = session.activity;
  final done = switch (session.kind) {
    PlannedKind.cardio when activity != null => fulfils(
      activity.type,
      actual?.cardioModalities ?? const {},
    ),
    PlannedKind.strength => actual?.lifted ?? false,
    PlannedKind.cardio when session.isAfterLifting =>
      (actual?.didAfterLifting ?? false) || (actual?.didCardio ?? false),
    PlannedKind.cardio => actual?.didCardio ?? false,
    PlannedKind.rest => false,
  };
  if (done && !session.day.isAfter(today)) return PlannedStatus.done;
  if (session.day.isBefore(today)) {
    return session.isRest ? PlannedStatus.done : PlannedStatus.missed;
  }
  return session.day == today ? PlannedStatus.today : PlannedStatus.upcoming;
}

/// Whether cardio done on [modalities] is the planned activity [type]: a
/// run on a run or the treadmill, a ride on any bike, a swim in the pool,
/// a hike on a hike or a walk; a sport or a hard day on anything.
bool fulfils(ActivityType type, Set<CardioModality> modalities) =>
    switch (type) {
      ActivityType.run => modalities.any(
        (m) => m == CardioModality.outdoorRun || m == CardioModality.treadmill,
      ),
      ActivityType.ride => modalities.any(
        (m) =>
            m == CardioModality.bike ||
            m == CardioModality.outdoorCycle ||
            m == CardioModality.airBike,
      ),
      ActivityType.swim => modalities.contains(CardioModality.swim),
      ActivityType.hike => modalities.any(
        (m) => m == CardioModality.hike || m == CardioModality.walk,
      ),
      ActivityType.sport || ActivityType.hardDay => modalities.isNotEmpty,
      ActivityType.strength || ActivityType.rest => false,
    };

/// The week in numbers: what the plan has against what was done.
class WeekTotals {
  const WeekTotals({
    required this.strengthPlanned,
    required this.strengthDone,
    required this.cardioPlanned,
    required this.cardioDone,
    required this.workSets,
    required this.cardioMinutesPlanned,
    required this.cardioMinutesDone,
    required this.zone2MinutesPlanned,
    this.zoneMinutesDone,
    this.cardioTargetMinutes,
  });

  /// Lifting days planned; a block after lifting is part of its day.
  final int strengthPlanned;

  /// Days with lifting done.
  final int strengthDone;

  /// Cardio sessions of their own planned and done; blocks after
  /// lifting are not counted here, only in the minutes.
  final int cardioPlanned;
  final int cardioDone;

  /// Working sets of lifting done this week.
  final int workSets;
  final int cardioMinutesPlanned;
  final int cardioMinutesDone;

  /// Minutes of the planned cardio meant for zone 2.
  final int zone2MinutesPlanned;

  /// Minutes done in zones 1–5, where a watch recorded them; `null` when
  /// none did.
  final List<int>? zoneMinutesDone;

  /// The week's cardio target (`CardioPrefs.weeklyMinutes`), when the
  /// lifter has one: what [cardioMinutesDone] is measured against.
  final int? cardioTargetMinutes;

  /// What the week's cardio minutes are measured against: the target,
  /// else what the plan has.
  int get cardioMinutesGoal => cardioTargetMinutes ?? cardioMinutesPlanned;

  int get sessionsPlanned => strengthPlanned + cardioPlanned;

  int get sessionsDone => strengthDone + cardioDone;
}

/// The totals of [plan] against [actuals] (the days of its week), the
/// cardio minutes against [cardioTarget] when there is one.
WeekTotals weekTotals(
  List<PlannedSession> plan,
  Map<CalendarDay, DayActual> actuals, {
  int? cardioTarget,
}) {
  final strength = plan.where((s) => s.kind == PlannedKind.strength);
  final cardio = plan.where((s) => s.kind == PlannedKind.cardio).toList();
  final sessions = cardio.where((s) => !s.isAfterLifting);
  final days = actuals.values;
  final zones = [for (final day in days) ?day.zoneSeconds];
  return WeekTotals(
    strengthPlanned: strength.length,
    strengthDone: days.where((d) => d.lifted).length,
    cardioPlanned: sessions.length,
    cardioDone: days.fold(0, (sum, d) => sum + d.cardioSessions),
    workSets: days.fold(0, (sum, d) => sum + d.workSets),
    cardioMinutesPlanned: cardio.fold(0, (sum, s) => sum + (s.minutes ?? 0)),
    cardioMinutesDone: days.fold(0, (sum, d) => sum + d.cardioMinutes),
    zone2MinutesPlanned: cardio
        .where((s) => s.cardio?.zone == 2)
        .fold(0, (sum, s) => sum + (s.minutes ?? 0)),
    zoneMinutesDone: zones.isEmpty
        ? null
        : [
            for (var zone = 0; zone < 5; zone++)
              (zones.fold(0, (s, z) => s + z[zone]) / 60).round(),
          ],
    cardioTargetMinutes: cardioTarget,
  );
}
