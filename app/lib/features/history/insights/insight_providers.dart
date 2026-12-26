import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/history_providers.dart';
import '../../../data/providers.dart';
import '../../../domain/stats/activity.dart';
import '../../../domain/stats/activity_year.dart';
import '../../../domain/stats/muscle_volume.dart';
import '../../../domain/stats/volume_period.dart';
import '../history_model.dart';

/// The training days of the whole log, worked out once each time the log
/// changes.
final activityLogProvider = Provider<AsyncValue<ActivityLog>>(
  (ref) => ref.watch(trainingLogProvider).whenData(ActivityLog.of),
);

/// One year of the activity map, keyed by the year and the weekday weeks
/// start on; `null` while the log loads.
final activityYearProvider = Provider.autoDispose
    .family<ActivityYear?, (int, int)>((ref, key) {
      final (year, firstWeekday) = key;
      final log = ref.watch(activityLogProvider).value;
      if (log == null) return null;
      return activityYearOf(
        log,
        year: year,
        now: ref.watch(clockProvider)(),
        firstWeekday: firstWeekday,
      );
    });

/// Weeks in a row with a workout up to now, by the weekday weeks start on.
final currentWeekRunProvider = Provider.autoDispose.family<int, int>((
  ref,
  firstWeekday,
) {
  final log = ref.watch(activityLogProvider).value;
  if (log == null) return 0;
  return currentWeekRun(
    log,
    now: ref.watch(clockProvider)(),
    firstWeekday: firstWeekday,
  );
});

/// The history list's entries by workout id, to show the workouts of a day.
final historyEntryByIdProvider = Provider<Map<String, HistoryEntry>>((ref) {
  final entries = ref.watch(historyEntriesProvider).value ?? const [];
  return {for (final entry in entries) entry.workout.id: entry};
});

/// The log boiled down for muscle volume, once each time it changes.
final volumeIndexProvider = Provider<AsyncValue<VolumeIndex>>(
  (ref) => ref.watch(trainingLogProvider).whenData(VolumeIndex.of),
);

/// Sets per muscle in one period; `null` while the log or the exercises
/// load.
final muscleVolumeProvider = Provider.autoDispose
    .family<MuscleVolume?, VolumePeriod>((ref, period) {
      final index = ref.watch(volumeIndexProvider).value;
      final exercises = ref.watch(exerciseCatalogueProvider).value;
      if (index == null || exercises == null) return null;
      return muscleVolumeOf(index, exercises, period);
    });

/// What fed one muscle in one period, newest first.
final muscleSourcesProvider = Provider.autoDispose
    .family<List<MuscleSource>, (String, VolumePeriod)>((ref, key) {
      final (muscle, period) = key;
      final index = ref.watch(volumeIndexProvider).value;
      final exercises = ref.watch(exerciseCatalogueProvider).value;
      if (index == null || exercises == null) return const [];
      return sourcesOf(muscle, index, exercises, period);
    });

/// The weekday weeks start on where the app is shown, as
/// `DateTime.monday`...`DateTime.sunday`.
int firstWeekdayOf(BuildContext context) {
  // Sunday is 0 for MaterialLocalizations and 7 for DateTime.
  final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
  return first == 0 ? DateTime.sunday : first;
}
