import '../heart_rate/heart_rate_choice.dart';
import '../watch/watch_link_facts.dart';

/// What a device does for a workout in progress: the Apple Watch and a
/// Bluetooth heart-rate strap, as the workout's Devices sheet shows them.
/// Only facts the phone has: link flags, readings and their age; nothing
/// is estimated (no link quality, there is no measurement of one).
enum DeviceKind { watch, strap }

/// Where a device stands, in the words the sheet uses.
enum DeviceState {
  /// Watch: the app runs the workout or a message reaches it now.
  /// Strap: connected and beats are coming in.
  live,

  /// Watch: it followed this workout, and nothing reaches it now (its app
  /// closed, out of range, off the wrist).
  notResponding,

  /// Watch: paired with the app on it, not opened for this workout.
  notOpen,

  /// Strap: looking for it.
  connecting,

  /// Strap: connected, but no fresh beat.
  noHeartRate,

  /// Strap: the connection dropped; it is tried again by itself.
  lost,
}

/// The header's one glance over every device: all live, something
/// connected but not working, or something not connected.
enum DeviceSignal { live, trouble, off }

/// The strap's connection as the phone's strap link reports it.
enum StrapLink { connecting, connected, lost }

class WorkoutDevice {
  const WorkoutDevice({
    required this.kind,
    required this.state,
    this.name,
    this.heartRate,
    this.battery,
    this.sendsToWatch = false,
  });

  final DeviceKind kind;
  final DeviceState state;

  /// The strap's own name.
  final String? name;

  /// The heart rate it gives now, when it gives a fresh one.
  final int? heartRate;

  /// The strap's battery in percent, as it reported it.
  final int? battery;

  /// The strap's beats go on to the watch's workout.
  final bool sendsToWatch;

  DeviceSignal get signal => switch (state) {
    DeviceState.live => DeviceSignal.live,
    DeviceState.notResponding ||
    DeviceState.noHeartRate ||
    DeviceState.lost => DeviceSignal.trouble,
    DeviceState.notOpen || DeviceState.connecting => DeviceSignal.off,
  };
}

/// The watch for a workout started at [startedAt]; `null` when there is
/// none to speak of: not an iPhone, the link not up yet, no watch paired,
/// or this app not on it (so a phone-only lifter sees nothing new).
///
/// Live while the watch's workout session is mirrored here or a message
/// reaches its app. Otherwise "not responding" once anything came from it
/// during this workout, else "not open". [heart] is the watch's latest
/// live reading of this workout, shown while fresh at [now].
WorkoutDevice? watchDeviceOf(
  WatchLinkFacts? facts, {
  required DateTime startedAt,
  required DateTime now,
  HeartReading? heart,
}) {
  if (facts == null ||
      !facts.isSupported ||
      !facts.isActivated ||
      !facts.isPaired ||
      !facts.isAppInstalled) {
    return null;
  }
  final isLive = facts.isMirrored || facts.isReachable;
  final heard = facts.heardAt;
  final state = isLive
      ? DeviceState.live
      : heard != null && !heard.isBefore(startedAt)
      ? DeviceState.notResponding
      : DeviceState.notOpen;
  return WorkoutDevice(
    kind: DeviceKind.watch,
    state: state,
    heartRate: isLive && _isFresh(heart, now) ? heart!.bpm : null,
  );
}

/// The strap the settings use for this workout; `null` without one (none
/// remembered, or the heart rate set to come from the watch or nowhere).
/// [link] `null` is a strap not being looked for.
WorkoutDevice? strapDeviceOf({
  required StrapLink? link,
  required String? name,
  required DateTime now,
  HeartReading? reading,
  int? battery,
  bool watchIsLive = false,
  bool forwardsToWatch = false,
}) {
  if (link == null) return null;
  final fresh = _isFresh(reading, now);
  final state = switch (link) {
    StrapLink.connecting => fresh ? DeviceState.live : DeviceState.connecting,
    StrapLink.connected => fresh ? DeviceState.live : DeviceState.noHeartRate,
    StrapLink.lost => DeviceState.lost,
  };
  final isLive = state == DeviceState.live;
  return WorkoutDevice(
    kind: DeviceKind.strap,
    state: state,
    name: name,
    heartRate: isLive ? reading!.bpm : null,
    battery: battery,
    sendsToWatch: isLive && watchIsLive && forwardsToWatch,
  );
}

/// What the header shows for [devices]: `null` (nothing at all) without
/// any; trouble when one is connected but not working; else live when
/// any one is live (a device not connected does not make it grey while
/// another works); else not connected.
DeviceSignal? deviceSignalOf(List<WorkoutDevice> devices) {
  if (devices.isEmpty) return null;
  final signals = devices.map((d) => d.signal).toSet();
  if (signals.contains(DeviceSignal.trouble)) return DeviceSignal.trouble;
  if (signals.contains(DeviceSignal.live)) return DeviceSignal.live;
  return DeviceSignal.off;
}

/// The devices to show of [devices]: all, except a strap that only stands
/// by while the watch is the preferred heart-rate source ([prefersWatch])
/// and gives a heart rate. Such a strap is still looked for in the
/// background, to stand in when the watch's sensor drops out, so it shows
/// again once it gives a heart rate or the watch stops giving one.
List<WorkoutDevice> devicesToShow(
  List<WorkoutDevice> devices, {
  required bool prefersWatch,
}) {
  final watchGivesHeart = devices.any(
    (d) => d.kind == DeviceKind.watch && d.heartRate != null,
  );
  if (!prefersWatch || !watchGivesHeart) return devices;
  return [
    for (final d in devices)
      if (d.kind != DeviceKind.strap || d.state == DeviceState.live) d,
  ];
}

bool _isFresh(HeartReading? reading, DateTime now) =>
    reading != null && now.difference(reading.at) < heartReadingFresh;
