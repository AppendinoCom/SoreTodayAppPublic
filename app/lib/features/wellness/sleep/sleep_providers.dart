import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/prefs_provider.dart';
import '../../../data/wellness/check_in_providers.dart';
import '../../../data/wellness/wellness_providers.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/sleep_day.dart';
import '../wellness_providers.dart';

/// What Sleep is calculated from (docs/WELLNESS.md part 2): the stored
/// nights, the check-ins, the training log's load points, the sleep goal
/// and the birth year. Empty while they load.
final sleepInputsProvider = Provider<SleepInputs>((ref) {
  final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
  final days = ref.watch(wellnessDaysProvider).value ?? const [];
  final checkIns = ref.watch(checkInsProvider).value ?? const [];
  final loads = ref.watch(dayLoadsProvider);
  return SleepInputs(
    days: {for (final day in days) day.day: day},
    checkIns: {for (final checkIn in checkIns) checkIn.day: checkIn},
    loadPoints: (day) => loads[day]?.total ?? 0,
    goal: prefs.wellness.sleepGoalMinutes,
    birthYear: prefs.birthYear,
  );
});

/// Sleep for a day: the night that ended on it (the watch's first, else
/// the check-in's), its score and parts, sleep needed and the sleep bank.
final sleepDayProvider = Provider.family<SleepDay, CalendarDay>(
  (ref, day) => sleepDayOf(ref.watch(sleepInputsProvider), day),
);
