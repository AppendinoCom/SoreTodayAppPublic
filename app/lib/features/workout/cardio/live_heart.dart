import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../domain/cardio/heart_zones.dart';
import '../../../domain/cardio/zone_live.dart';
import '../../../domain/heart_rate/heart_rate_choice.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../heart_rate/strap_provider.dart';
import '../watch/watch_live_view.dart';

/// The heart rate to show now, from the source the settings pick (a
/// strap, the watch's live reading); `null` without a fresh one.
HeartReading? liveHeartReading(WidgetRef ref) {
  final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
  final live = ref.watch(watchLiveProvider).value;
  final bpm = live?.heartRate;
  return chooseHeartRate(
    prefs.heartRateSource,
    primary: prefs.heartRatePrimary,
    now: ref.read(clockProvider)(),
    strap: ref.watch(strapProvider).reading,
    watch: bpm == null
        ? null
        : (bpm: bpm, source: live!.source ?? 'Apple Watch', at: live.at),
  );
}

/// The phone's own count of time in zones and the average heart rate of
/// each live session (by `workoutId/exercise key`), for when no watch
/// counts them (a strap only).
final liveZoneTrackersProvider =
    NotifierProvider<LiveZoneTrackers, Map<String, ZoneTracker>>(
      LiveZoneTrackers.new,
    );

class LiveZoneTrackers extends Notifier<Map<String, ZoneTracker>> {
  @override
  Map<String, ZoneTracker> build() => const {};

  void add(
    String key,
    int? bpm,
    DateTime at, {
    required HeartZones zones,
    required bool isPaused,
  }) {
    final tracker = state[key] ?? const ZoneTracker();
    state = {
      ...state,
      key: tracker.add(bpm, at, zones: zones, isPaused: isPaused),
    };
  }

  /// Forgets the count of [key], once its session is logged.
  void reset(String key) => state = {...state}..remove(key);
}
