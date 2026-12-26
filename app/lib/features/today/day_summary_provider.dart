import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/cardio_providers.dart';
import '../../data/history_providers.dart';
import '../../data/providers.dart';
import '../../domain/cardio/cardio.dart';
import '../../domain/stats/records.dart';
import '../../domain/today/day_summary.dart';
import '../../domain/week_plan/calendar_day.dart';
import 'today_outlook_provider.dart';

/// What today's finished sessions came to: each with its numbers and
/// records (against everything before it, as the history counts them),
/// and the day's total. Named as Today names them.
final todaySummaryProvider = Provider<DaySummary>((ref) {
  final log = ref.watch(trainingLogProvider).value;
  if (log == null) return DaySummary.empty;
  final today = CalendarDay.of(ref.watch(clockProvider)());
  if (!log.any((w) => CalendarDay.of(w.startedAt) == today)) {
    return DaySummary.empty;
  }
  final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
  final distanceIds = distanceExerciseIds(exercises.values);
  final outlook = ref.watch(todayOutlookProvider);
  final titles = {
    for (final s in [...?outlook?.done, ...?outlook?.inProgress])
      s.workoutId: s.title,
  };
  return daySummary(
    log: log,
    day: today,
    titleOf: (w) => titles[w.id] ?? w.name ?? w.plan?.name ?? '',
    distanceIds: distanceIds,
    records: recordsByWorkout(log, distanceIds: distanceIds),
    modalities: {
      for (final c in ref.watch(cardioActivitiesProvider))
        if (CalendarDay.of(c.at) == today) c.workoutId: c.modality,
    },
  );
});
