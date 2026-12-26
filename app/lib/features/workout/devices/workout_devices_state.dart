import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../domain/devices/workout_devices.dart';
import '../../../domain/heart_rate/heart_rate_choice.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/watch/watch_heart.dart';
import '../../../domain/watch/watch_link_facts.dart';
import '../../heart_rate/strap_provider.dart';
import '../watch/watch_live_view.dart';
import '../watch/watch_state_provider.dart';

/// What the phone knows of the watch link, kept current: asked once, then
/// each change the native layer pushes, and asked again when the app comes
/// back to the foreground. `null`: no native layer (not an iPhone, tests).
final watchLinkProvider = StreamProvider.autoDispose<WatchLinkFacts?>((
  ref,
) async* {
  final channel = ref.watch(watchChannelProvider);
  final updates = StreamController<WatchLinkFacts?>();
  final pushed = channel.linkChanges.listen(updates.add);
  final resumed = AppLifecycleListener(
    onResume: () async => updates.add(await channel.linkStatus()),
  );
  ref.onDispose(() {
    unawaited(pushed.cancel());
    resumed.dispose();
    unawaited(updates.close());
  });
  yield await channel.linkStatus();
  yield* updates.stream;
});

/// The watch's own heart rate, sent in every part of a workout.
final watchHeartProvider = StreamProvider.autoDispose<WatchHeart>(
  (ref) => ref.watch(watchChannelProvider).heart,
);

/// The watch's latest heart reading of the workout [workoutId], its own
/// sensor's or a cardio session's ([watchHeartReading]).
HeartReading? watchHeartOf(WidgetRef ref, String workoutId) =>
    watchHeartReading(
      workoutId: workoutId,
      own: ref.watch(watchHeartProvider).value,
      live: ref.watch(watchLiveProvider).value,
    );

/// The devices that take part in the workout [workoutId] started at
/// [startedAt], as they stand now: the watch, then the strap; a strap that
/// only stands by for the watch is left out ([devicesToShow]).
List<WorkoutDevice> workoutDevicesOf(
  WidgetRef ref, {
  required String workoutId,
  required DateTime startedAt,
}) {
  final now = ref.read(clockProvider)();
  final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
  final watch = watchDeviceOf(
    ref.watch(watchLinkProvider).value,
    startedAt: startedAt,
    now: now,
    heart: watchHeartOf(ref, workoutId),
  );
  final strap = ref.watch(strapProvider);
  final devices = [
    ?watch,
    ?strapDeviceOf(
      link: switch (strap.status) {
        StrapStatus.none => null,
        StrapStatus.connecting => StrapLink.connecting,
        StrapStatus.connected => StrapLink.connected,
        StrapStatus.disconnected => StrapLink.lost,
      },
      name: strap.name,
      now: now,
      reading: strap.reading,
      battery: strap.battery,
      watchIsLive: watch?.state == DeviceState.live,
      forwardsToWatch: forwardsStrapToWatch(prefs.heartRateSource),
    ),
  ];
  return devicesToShow(
    devices,
    prefersWatch: shownPrimary(prefs) == HeartRatePrimary.watch,
  );
}

/// Rebuilds every few seconds, so that a reading that stopped coming
/// shows as such without anything else changing.
class DevicesTicker extends StatefulWidget {
  const DevicesTicker({required this.builder, super.key});

  final WidgetBuilder builder;

  @override
  State<DevicesTicker> createState() => _DevicesTickerState();
}

class _DevicesTickerState extends State<DevicesTicker> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
