import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../domain/settings/app_focus.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/energy.dart';
import '../../../domain/wellness/strain.dart';
import '../../../domain/wellness/stress_line.dart';
import '../readiness/plan_today.dart';
import '../readiness/readiness_providers.dart';
import '../sleep/sleep_providers.dart';
import '../wellness_providers.dart';

/// Energy now and by tonight for today (docs/WELLNESS.md §7.2): from this
/// morning's Readiness, the wake time, the Strain so far and planned, the
/// stress answer and the usual bedtime. Worked out from the clock each
/// time it is read; nothing is stored. `null` without a Readiness or a
/// wake time.
final todayEnergyProvider = Provider<EnergyEstimate?>((ref) {
  final today = ref.watch(wellnessTodayProvider);
  final inputs = ref.watch(sleepInputsProvider);
  final strain = dayStrainOf(ref.watch(dayLoadsProvider), today);
  // Wellness focus plans no training, so *By tonight* is today's activity
  // so far (docs/APP_FOCUS.md 3.4).
  final wellness = ref.watch(prefsProvider).value?.focus == AppFocus.wellness;
  final planned = wellness ? null : ref.watch(planTodayProvider).expectedStrain;
  return energyEstimateOf(
    readiness: ref.watch(readinessOfProvider(today))?.score,
    wokeAt: wokeAtOf(inputs.nightOf(today), today),
    now: ref.watch(clockProvider)(),
    // The Strain as shown, so the sum in the *i* adds up.
    strainSoFar: strain.shown.toDouble(),
    strainByTonight: planned?.roundToDouble(),
    stress: inputs.checkIns[today]?.stress,
    // The night that ends tomorrow goes to bed at the usual time of the
    // seven nights up to last night (§2.1).
    usualBedtime: inputs.usualBedtimeBefore(today.addDays(1)),
  );
});

/// The Energy card of the Wellness tab: only on today, with Wellness, its
/// scores and the Energy switch on, and only with a Readiness and a wake
/// time.
final energyCardProvider = Provider<EnergyEstimate?>((ref) {
  final prefs = ref.watch(prefsProvider).value?.wellness;
  if (prefs == null || !prefs.active || !prefs.scores || !prefs.energyShown) {
    return null;
  }
  final day = ref.watch(wellnessShownDayProvider);
  if (day != ref.watch(wellnessTodayProvider)) return null;
  return ref.watch(todayEnergyProvider);
});

/// The stress answers of the 14 days that end on a day (§7.1).
final stressLineProvider = Provider.family<StressLine, CalendarDay>(
  (ref, day) => stressLineOf(ref.watch(sleepInputsProvider).checkIns, day),
);
