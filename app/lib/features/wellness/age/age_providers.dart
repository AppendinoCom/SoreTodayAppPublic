import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/history_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/stats/training_sets.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/biological_age.dart';
import '../sleep/sleep_providers.dart';
import '../wellness_providers.dart';

/// The minutes of logged training of each day, by the day a workout
/// started on: start to finish, or to the last set of one never finished.
final trainingMinutesProvider = Provider<Map<CalendarDay, double>>((ref) {
  final log = ref.watch(trainingLogProvider).value ?? const [];
  final minutes = <CalendarDay, double>{};
  for (final workout in log) {
    final duration = workoutDuration(workout);
    if (duration == null) continue;
    final day = CalendarDay.of(workout.startedAt);
    minutes[day] = (minutes[day] ?? 0) + duration.inSeconds / 60;
  }
  return minutes;
});

/// The biological age of a day (docs/WELLNESS.md part 9): sleep, heart
/// and stress of the 30 days up to it, training of the 14.
final biologicalAgeProvider = Provider.family<BiologicalAge, CalendarDay>((
  ref,
  day,
) {
  final minutes = ref.watch(trainingMinutesProvider);
  final loads = ref.watch(dayLoadsProvider);
  return biologicalAgeOf(
    ageHabitsOf(
      sleep: ref.watch(sleepInputsProvider),
      on: day,
      trainingMinutes: (d) => minutes[d] ?? 0,
      lifted: (d) => (loads[d]?.lifting ?? 0) > 0,
      birthYear: ref.watch(prefsProvider).value?.birthYear,
    ),
  );
});
