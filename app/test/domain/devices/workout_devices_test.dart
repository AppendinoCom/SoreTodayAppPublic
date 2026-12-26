import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/devices/workout_devices.dart';
import 'package:soretoday/domain/watch/watch_link_facts.dart';

final _start = DateTime.utc(2026, 12, 10, 17);
final _now = _start.add(const Duration(minutes: 20));

WatchLinkFacts _facts({
  bool paired = true,
  bool installed = true,
  bool reachable = false,
  bool mirrored = false,
  DateTime? heardAt,
}) => WatchLinkFacts(
  isSupported: true,
  isActivated: true,
  isPaired: paired,
  isAppInstalled: installed,
  isReachable: reachable,
  isMirrored: mirrored,
  heardAt: heardAt,
);

WorkoutDevice? _watch(
  WatchLinkFacts? facts, {
  int? bpm,
  Duration age = .zero,
}) => watchDeviceOf(
  facts,
  startedAt: _start,
  now: _now,
  heart: bpm == null
      ? null
      : (bpm: bpm, source: 'Apple Watch', at: _now.subtract(age)),
);

void main() {
  group('the watch', () {
    test('nothing for a phone-only lifter, or before the link is known', () {
      expect(_watch(null), isNull);
      expect(_watch(const WatchLinkFacts()), isNull);
      expect(_watch(_facts(paired: false)), isNull);
      expect(_watch(_facts(installed: false)), isNull, reason: 'app not on it');
    });

    test('live while mirrored or reachable', () {
      expect(_watch(_facts(mirrored: true))?.state, DeviceState.live);
      expect(_watch(_facts(reachable: true))?.state, DeviceState.live);
      expect(_watch(_facts(reachable: true))?.signal, DeviceSignal.live);
    });

    test('heard during this workout and unreachable now: not responding', () {
      final gone = _watch(
        _facts(heardAt: _start.add(const Duration(minutes: 3))),
      );
      expect(gone?.state, DeviceState.notResponding);
      expect(gone?.signal, DeviceSignal.trouble);
    });

    test('never heard during this workout: not open', () {
      expect(_watch(_facts())?.state, DeviceState.notOpen);
      final before = _watch(
        _facts(heardAt: _start.subtract(const Duration(hours: 1))),
      );
      expect(before?.state, DeviceState.notOpen);
      expect(before?.signal, DeviceSignal.off);
    });

    test('heart rate only while fresh and live', () {
      expect(_watch(_facts(mirrored: true), bpm: 131)?.heartRate, 131);
      expect(
        _watch(
          _facts(mirrored: true),
          bpm: 131,
          age: const Duration(seconds: 30),
        )?.heartRate,
        isNull,
      );
      expect(
        _watch(_facts(heardAt: _start), bpm: 131)?.heartRate,
        isNull,
        reason: 'not live: an old reading says nothing',
      );
    });
  });

  group('the strap', () {
    WorkoutDevice? strap(
      StrapLink? link, {
      Duration? age,
      bool watchLive = false,
    }) => strapDeviceOf(
      link: link,
      name: 'Polar H10',
      now: _now,
      reading: age == null
          ? null
          : (bpm: 142, source: 'Polar H10', at: _now.subtract(age)),
      battery: 80,
      watchIsLive: watchLive,
      forwardsToWatch: true,
    );

    test('none set up: nothing', () => expect(strap(null), isNull));

    test('beats coming in: live with the heart rate', () {
      final live = strap(StrapLink.connected, age: const Duration(seconds: 2));
      expect(live?.state, DeviceState.live);
      expect(live?.heartRate, 142);
      expect(live?.battery, 80);
      expect(live?.sendsToWatch, isFalse, reason: 'no live watch');
      expect(
        strap(StrapLink.connected, age: .zero, watchLive: true)?.sendsToWatch,
        isTrue,
      );
    });

    test('connected without fresh beats, or lost: trouble', () {
      expect(
        strap(StrapLink.connected, age: const Duration(seconds: 30))?.state,
        DeviceState.noHeartRate,
      );
      expect(strap(StrapLink.connected)?.signal, DeviceSignal.trouble);
      expect(strap(StrapLink.lost)?.state, DeviceState.lost);
      expect(strap(StrapLink.lost)?.signal, DeviceSignal.trouble);
    });

    test('looking for it: not connected yet', () {
      expect(strap(StrapLink.connecting)?.state, DeviceState.connecting);
      expect(strap(StrapLink.connecting)?.signal, DeviceSignal.off);
    });
  });

  test('the header: trouble first, then live when any is, and nothing without devices', () {
    const live = WorkoutDevice(kind: DeviceKind.watch, state: DeviceState.live);
    const off = WorkoutDevice(
      kind: DeviceKind.watch,
      state: DeviceState.notOpen,
    );
    const lost = WorkoutDevice(kind: DeviceKind.strap, state: DeviceState.lost);
    expect(deviceSignalOf(const []), isNull);
    expect(deviceSignalOf(const [live]), DeviceSignal.live);
    expect(deviceSignalOf(const [live, off]), DeviceSignal.live);
    expect(deviceSignalOf(const [off]), DeviceSignal.off);
    expect(deviceSignalOf(const [off, lost]), DeviceSignal.trouble);
  });

  test('a strap standing by for a watch that gives heart rate is hidden', () {
    const watchHeart = WorkoutDevice(
      kind: DeviceKind.watch,
      state: DeviceState.live,
      heartRate: 104,
    );
    const watchSilent = WorkoutDevice(
      kind: DeviceKind.watch,
      state: DeviceState.live,
    );
    const connecting = WorkoutDevice(
      kind: DeviceKind.strap,
      state: DeviceState.connecting,
    );
    const strapLive = WorkoutDevice(
      kind: DeviceKind.strap,
      state: DeviceState.live,
      heartRate: 130,
    );
    expect(devicesToShow(const [watchHeart, connecting], prefersWatch: true), [
      watchHeart,
    ]);
    expect(devicesToShow(const [watchSilent, connecting], prefersWatch: true), [
      watchSilent,
      connecting,
    ], reason: 'the watch gives none: the strap is the one to watch');
    expect(devicesToShow(const [watchHeart, strapLive], prefersWatch: true), [
      watchHeart,
      strapLive,
    ]);
    expect(devicesToShow(const [watchHeart, connecting], prefersWatch: false), [
      watchHeart,
      connecting,
    ]);
  });
}
