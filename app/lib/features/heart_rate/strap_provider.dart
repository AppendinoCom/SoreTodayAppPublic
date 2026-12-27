import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/heart_rate/strap_link.dart';
import '../../data/language_providers.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/heart_rate/heart_rate_choice.dart';
import '../../domain/heart_rate/heart_tally.dart';
import '../../domain/settings/app_prefs.dart';
import '../settings/heart_zones_provider.dart';
import '../workout/watch/watch_state_provider.dart';

final strapLinkProvider = Provider<StrapLink>((ref) => BleStrapLink());

enum StrapStatus { none, connecting, connected, disconnected }

/// The strap paired to the phone right now.
class StrapState {
  const StrapState({
    this.status = StrapStatus.none,
    this.name,
    this.battery,
    this.reading,
  });

  final StrapStatus status;
  final String? name;
  final int? battery;
  final HeartReading? reading;

  StrapState copyWith({
    StrapStatus? status,
    int? battery,
    HeartReading? reading,
  }) => StrapState(
    status: status ?? this.status,
    name: name,
    battery: battery ?? this.battery,
    reading: reading ?? this.reading,
  );
}

/// Keeps the remembered strap connected while anything watches it (the
/// workout screen, the heart-rate settings), counts its readings for the
/// phone's own cardio segments and forwards them to the watch.
final strapProvider = NotifierProvider.autoDispose<StrapController, StrapState>(
  StrapController.new,
);

class StrapController extends Notifier<StrapState> {
  final _tally = HeartTally();

  @override
  StrapState build() {
    // Only what the link depends on: a change of any other setting (the
    // preferred source in the Devices sheet) must not reconnect the strap.
    final (id, strapName, source) = ref.watch(
      prefsProvider.select((stored) {
        final prefs = stored.value ?? const AppPrefs();
        return (prefs.strapId, prefs.strapName, prefs.heartRateSource);
      }),
    );
    // Followed, not watched: zones worked out anew (Health answers a moment
    // after the workout opens) must not drop the strap and look for it again.
    ref.listen(
      heartZonesProvider,
      (_, zones) => _tally.zones = zones,
      fireImmediately: true,
    );
    if (id == null ||
        source == HeartRateSource.watch ||
        source == HeartRateSource.none) {
      return const StrapState();
    }
    final name = strapName ?? ref.read(appTextsProvider).heartRateStrap;
    final channel = ref.read(watchChannelProvider);
    final clock = ref.read(clockProvider);
    final subscription = ref.read(strapLinkProvider).connect(id).listen((e) {
      switch (e) {
        case StrapConnected():
          state = state.copyWith(status: StrapStatus.connected);
        case StrapDisconnected():
          state = state.copyWith(status: StrapStatus.disconnected);
        case StrapBattery(:final percent):
          state = state.copyWith(battery: percent);
        case StrapBeat(:final measurement):
          // A strap that lost the skin sends 0: no reading, not a heart rate.
          if (measurement.bpm <= 0) return;
          final now = clock();
          state = state.copyWith(
            status: StrapStatus.connected,
            reading: (bpm: measurement.bpm, source: name, at: now),
          );
          _tally.add(measurement.bpm, now);
          if (forwardsStrapToWatch(source)) {
            unawaited(channel.sendStrap(measurement.bpm, name));
          }
      }
    }, onError: (_) {});
    ref.onDispose(subscription.cancel);
    return StrapState(status: StrapStatus.connecting, name: name);
  }

  /// Counts the heart rate of the segment on from here (it was started
  /// over); gives back what takes that back.
  void Function() restartTally() => _tally.restart();

  /// The heart rate since the last call: for a segment timed on the phone.
  ({int average, int max, List<int>? zoneSeconds})? takeTally() =>
      _tally.take();
}
