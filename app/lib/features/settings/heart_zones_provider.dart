import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/health/health_providers.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/cardio/heart_zones.dart';
import '../../domain/heart_rate/lifter_zones.dart';
import '../../domain/settings/app_prefs.dart';

/// The heart-rate zones in use (docs/WATCH_APP.md §4): the lifter's own
/// boundaries, else from the heart-rate reserve with the resting rate
/// from Health (the median of the readiness days) and the maximum set or
/// estimated from the year of birth. `null` while nothing is known.
final heartZonesProvider = Provider<HeartZones?>((ref) {
  final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
  final readiness = ref.watch(readinessInputsProvider).value;
  final now = ref.read(clockProvider)();
  return zonesOfPrefs(
    prefs,
    resting: medianHeartRate(readiness?.restingHeartRate.values ?? const []),
    year: now.year,
  );
});

/// The zones worked out for the lifter whatever they typed themselves
/// ([automaticZonesOf]); `null` when nothing is known of their heart.
final automaticHeartZonesProvider = Provider<AutomaticZones?>((ref) {
  final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
  final readiness = ref.watch(readinessInputsProvider).value;
  return automaticZonesOf(
    prefs,
    resting: medianHeartRate(readiness?.restingHeartRate.values ?? const []),
    year: ref.read(clockProvider)().year,
  );
});

/// The zones a live cardio session shows and the watch gets: the
/// lifter's own ([heartZonesProvider]), else from the maximum heart rate
/// alone (set, or estimated from the year of birth, or assumed), so the
/// zone row always has zones to show.
final liveHeartZonesProvider = Provider<HeartZones>((ref) {
  final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
  final readiness = ref.watch(readinessInputsProvider).value;
  return liveZonesOfPrefs(
    prefs,
    resting: medianHeartRate(readiness?.restingHeartRate.values ?? const []),
    year: ref.read(clockProvider)().year,
  );
});
