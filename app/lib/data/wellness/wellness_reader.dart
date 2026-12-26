import '../../domain/health/health_store.dart';
import '../../domain/wellness/sleep_sessions.dart';
import '../../domain/wellness/wellness_day.dart';
import '../../domain/wellness/wellness_day_builder.dart';
import '../../domain/week_plan/calendar_day.dart';

/// Reads stretches of days from the health store and builds their
/// wellness days (docs/WELLNESS.md §1.3).
class WellnessReader {
  WellnessReader(this.store);

  final HealthStore store;

  /// The days [first] to [last] that have ended or are under way at [now];
  /// `null` when any read of the store failed, so no day is built from part
  /// of its data. The store is read from midday two days before [first], so
  /// the night before and the waking day before each night are there.
  Future<List<WellnessDay>?> read(
    CalendarDay first,
    CalendarDay last,
    DateTime now,
  ) async {
    final today = CalendarDay.of(now);
    if (last.isAfter(today)) last = today;
    if (first.isAfter(last)) return const [];
    final from = first.addDays(-2).at(12, 0);
    final end = last.addDays(1).at(0, 0);
    final to = end.isAfter(now) ? now : end;
    final days = [
      for (var day = first; !day.isAfter(last); day = day.addDays(1)) day,
    ];
    final read = await _read(from, to, days, now);
    if (read == null) return null;
    return [for (final day in days) wellnessDayOf(day, read)];
  }

  Future<WellnessRead?> _read(
    DateTime from,
    DateTime to,
    List<CalendarDay> days,
    DateTime now,
  ) async {
    // One read after the other, stopping at the first that failed.
    final stages = await store.sleepStages(from, to);
    if (stages == null) return null;
    final heartRates = await store.heartRates(from, to);
    if (heartRates == null) return null;
    final restingRates = await store.restingHeartRates(from, to);
    if (restingRates == null) return null;
    final hrv = await store.heartRateVariability(from, to);
    if (hrv == null) return null;
    final breathing = await store.respiratoryRates(from, to);
    if (breathing == null) return null;
    final oxygen = await store.bloodOxygen(from, to);
    if (oxygen == null) return null;
    final temperatures = await store.sleepTemperatures(from, to);
    if (temperatures == null) return null;
    final vo2Max = await store.vo2Max(from, to);
    if (vo2Max == null) return null;
    final workouts = await store.recordedWorkouts(from, to);
    if (workouts == null) return null;
    final steps = await _totals(ActivityTotal.steps, days, now);
    if (steps == null) return null;
    final energy = await _totals(ActivityTotal.activeEnergy, days, now);
    if (energy == null) return null;
    return WellnessRead(
      sessions: sleepSessions(stages),
      heartRates: heartRates,
      restingRates: restingRates,
      hrv: hrv,
      respiratoryRates: breathing,
      bloodOxygen: oxygen,
      temperatures: temperatures,
      vo2Max: vo2Max,
      workouts: [
        for (final workout in workouts)
          (start: workout.start, end: workout.end),
      ],
      steps: steps,
      activeEnergy: energy,
    );
  }

  Future<Map<CalendarDay, double>?> _totals(
    ActivityTotal kind,
    List<CalendarDay> days,
    DateTime now,
  ) async {
    final totals = <CalendarDay, double>{};
    for (final day in days) {
      final end = day.addDays(1).at(0, 0);
      final read = await store.activityTotal(
        kind,
        day.at(0, 0),
        end.isAfter(now) ? now : end,
      );
      if (read == null) return null;
      if (read.total case final total?) totals[day] = total;
    }
    return totals;
  }
}
