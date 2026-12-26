import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/history_providers.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../data/recovery_providers.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/wellness/load_points.dart';
import '../../domain/wellness/soreness.dart';

/// The load points of every day of the log, lifting and cardio apart.
/// Empty while the log or the catalogue loads.
final dayLoadsProvider = Provider<Map<CalendarDay, DayLoad>>((ref) {
  final log = ref.watch(trainingLogProvider).value ?? const [];
  final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
  return dayLoadsOf(log, exercises);
});

/// The workouts of every day in load points, earliest first; days without
/// any left out.
final daySessionsProvider = Provider<Map<CalendarDay, List<SessionLoad>>>((
  ref,
) {
  final log = ref.watch(trainingLogProvider).value ?? const [];
  final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
  final byDay = <CalendarDay, List<SessionLoad>>{};
  for (final workout in log) {
    final session = sessionLoadOf(workout, exercises);
    if (session.total <= 0) continue;
    byDay.putIfAbsent(CalendarDay.of(workout.startedAt), () => []).add(session);
  }
  for (final sessions in byDay.values) {
    sessions.sort((a, b) => a.workout.startedAt.compareTo(b.workout.startedAt));
  }
  return byDay;
});

/// Each workout of a day in load points, earliest first.
final sessionLoadsProvider = Provider.family<List<SessionLoad>, CalendarDay>(
  (ref, day) => ref.watch(daySessionsProvider)[day] ?? const [],
);

/// The day of the first workout of the log; `null` with none.
final logStartProvider = Provider<CalendarDay?>((ref) {
  final log = ref.watch(trainingLogProvider).value ?? const [];
  if (log.isEmpty) return null;
  var first = log.first.startedAt;
  for (final workout in log) {
    if (workout.startedAt.isBefore(first)) first = workout.startedAt;
  }
  return CalendarDay.of(first);
});

/// Today, as the clock says.
final wellnessTodayProvider = Provider<CalendarDay>(
  (ref) => CalendarDay.of(ref.watch(clockProvider)()),
);

/// The day the lifter paged to on the Wellness tab; `null` is today.
class WellnessDayChoice extends Notifier<CalendarDay?> {
  @override
  CalendarDay? build() => null;

  void select(CalendarDay day) =>
      state = day == ref.read(wellnessTodayProvider) ? null : day;
}

final wellnessDayChoiceProvider =
    NotifierProvider<WellnessDayChoice, CalendarDay?>(WellnessDayChoice.new);

/// The day the Wellness tab and its pages show.
final wellnessShownDayProvider = Provider<CalendarDay>(
  (ref) =>
      ref.watch(wellnessDayChoiceProvider) ?? ref.watch(wellnessTodayProvider),
);

/// The soreness line for Today (docs/WELLNESS.md §3.3): only with Wellness
/// and its Soreness switch on, and only while a muscle still recovers.
final sorenessProvider = Provider<Soreness?>((ref) {
  final prefs = ref.watch(prefsProvider).value?.wellness;
  if (prefs == null || !prefs.active || !prefs.sorenessOnToday) return null;
  final log = ref.watch(trainingLogProvider).value ?? const [];
  return sorenessOf(ref.watch(recoveryProvider), log);
});
