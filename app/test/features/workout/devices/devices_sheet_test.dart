import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/heart_rate/strap_link.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/watch/watch_channel.dart';
import 'package:soretoday/domain/heart_rate/heart_rate_measurement.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/watch/watch_heart.dart';
import 'package:soretoday/domain/watch/watch_link_facts.dart';
import 'package:soretoday/domain/watch/watch_live.dart';
import 'package:soretoday/features/heart_rate/strap_provider.dart';
import 'package:soretoday/features/workout/watch/watch_state_provider.dart';

import '../workout_harness.dart';

/// A phone whose watch link says what the test says.
class _LinkChannel extends WatchChannel {
  _LinkChannel(this.facts) : super(isSupported: false);

  WatchLinkFacts? facts;
  final changes = StreamController<WatchLinkFacts>.broadcast();
  final hearts = StreamController<WatchHeart>.broadcast();
  var opens = 0;

  void change(WatchLinkFacts next) {
    facts = next;
    changes.add(next);
  }

  @override
  Future<WatchLinkFacts?> linkStatus() async => facts;

  @override
  Stream<WatchLinkFacts> get linkChanges => changes.stream;

  @override
  Stream<WatchLive> get live => const Stream.empty();

  @override
  Stream<WatchHeart> get heart => hearts.stream;

  @override
  Future<bool> startWatchApp() async {
    opens++;
    return true;
  }
}

class _Strap implements StrapLink {
  final events = StreamController<StrapEvent>.broadcast();

  @override
  Stream<StrapEvent> connect(String id) => events.stream;

  @override
  Stream<List<StrapFound>> scan({
    Duration time = const Duration(seconds: 15),
  }) => const Stream.empty();
}

WatchLinkFacts _watch({bool reachable = false, DateTime? heardAt}) =>
    WatchLinkFacts(
      isSupported: true,
      isActivated: true,
      isPaired: true,
      isAppInstalled: true,
      isReachable: reachable,
      heardAt: heardAt,
    );

Finder _signal(String name) => find.byKey(ValueKey('devices_$name'));

void main() {
  testWidgets('a phone without a watch or strap shows nothing new', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(
      overrides: [watchChannelProvider.overrideWithValue(_LinkChannel(null))],
    );
    for (final name in ['live', 'trouble', 'off']) {
      expect(_signal(name), findsNothing);
    }
  });

  testWidgets('a paired watch without this app shows nothing either', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    const facts = WatchLinkFacts(
      isSupported: true,
      isActivated: true,
      isPaired: true,
    );
    await h.open(
      overrides: [watchChannelProvider.overrideWithValue(_LinkChannel(facts))],
    );
    expect(_signal('off'), findsNothing);
  });

  testWidgets('the watch live, then gone quiet: the header and the sheet '
      'follow, and Open on watch asks it', (tester) async {
    final h = WorkoutHarness(tester);
    final channel = _LinkChannel(_watch(reachable: true));
    await h.open(overrides: [watchChannelProvider.overrideWithValue(channel)]);
    expect(_signal('live'), findsOneWidget);

    await h.tap(_signal('live'));
    expect(find.text('Devices'), findsOneWidget);
    expect(find.text('Apple Watch'), findsOneWidget);
    expect(find.text('Live'), findsOneWidget);
    expect(find.text('Your sets and the rest timer'), findsOneWidget);
    expect(find.text('Open on watch'), findsNothing);

    channel.change(_watch(heardAt: WorkoutHarness.start));
    await tester.pumpAndSettle();
    expect(find.text('Not responding'), findsOneWidget);
    await h.tap(find.text('Open on watch'));
    expect(channel.opens, 1);
    expect(find.text('Asked the watch to open the workout.'), findsOneWidget);

    await tester.tapAt(const Offset(20, 40));
    await tester.pumpAndSettle();
    expect(_signal('trouble'), findsOneWidget);
  });

  testWidgets('a watch with the app that has not opened this workout', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(
      overrides: [
        watchChannelProvider.overrideWithValue(_LinkChannel(_watch())),
      ],
    );
    expect(_signal('off'), findsOneWidget);
    await h.tap(_signal('off'));
    expect(find.text('Not open'), findsOneWidget);
    expect(find.text('Open on watch'), findsOneWidget);
  });

  testWidgets('a strap: connecting, then live with its heart rate and '
      'battery', (tester) async {
    final h = WorkoutHarness(tester);
    final strap = _Strap();
    await h.open(
      prefs: const {
        AppPrefs.keyStrapId: 'strap-1',
        AppPrefs.keyStrapName: 'Polar H10',
      },
      overrides: [
        watchChannelProvider.overrideWithValue(_LinkChannel(null)),
        strapLinkProvider.overrideWithValue(strap),
      ],
    );
    expect(_signal('off'), findsOneWidget, reason: 'connecting');
    strap.events
      ..add(const StrapConnected())
      ..add(const StrapBattery(80))
      ..add(const StrapBeat(HeartRateMeasurement(bpm: 138)));
    await tester.pumpAndSettle();
    expect(_signal('live'), findsOneWidget);
    await h.tap(_signal('live'));
    expect(find.text('Polar H10'), findsOneWidget);
    expect(find.text('Heart rate · 138 bpm · Battery 80%'), findsOneWidget);

    strap.events.add(const StrapDisconnected());
    await tester.pumpAndSettle();
    expect(find.text('Connection lost'), findsOneWidget);
    expect(find.text('Heart rate settings'), findsOneWidget);
  });

  testWidgets('with the watch and a strap, the sheet picks the primary heart '
      'rate source, says which is in use and falls back', (tester) async {
    final h = WorkoutHarness(tester);
    final strap = _Strap();
    await h.open(
      prefs: const {
        AppPrefs.keyStrapId: 'strap-1',
        AppPrefs.keyStrapName: 'Polar H10',
      },
      overrides: [
        watchChannelProvider.overrideWithValue(
          _LinkChannel(_watch(reachable: true)),
        ),
        strapLinkProvider.overrideWithValue(strap),
      ],
    );
    strap.events
      ..add(const StrapConnected())
      ..add(const StrapBeat(HeartRateMeasurement(bpm: 131)));
    await tester.pumpAndSettle();
    await h.tap(_signal('live'));
    final picker = find.byKey(const Key('heart_source_picker'));
    expect(picker, findsOneWidget);
    expect(find.text('Using Polar H10'), findsOneWidget);

    await tester.tap(
      find.descendant(of: picker, matching: find.text('Apple Watch')),
    );
    await tester.pumpAndSettle();
    final stored = await SettingsRepository(h.db).all();
    expect(stored[AppPrefs.keyHeartRatePrimary], 'watch');
    expect(stored[AppPrefs.keyHeartRateSource], 'automatic');
    // The watch sends no heart rate here: the strap stands in.
    expect(
      find.text('Apple Watch is not sending · using Polar H10'),
      findsOneWidget,
    );
    strap.events.add(const StrapBeat(HeartRateMeasurement(bpm: 133)));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('133 bpm'),
      findsOneWidget,
      reason: 'the strap kept its link through the change',
    );
  });

  testWidgets('with the heart rate from the watch alone, a remembered strap '
      'is still offered, and picking it connects it', (tester) async {
    final h = WorkoutHarness(tester);
    final strap = _Strap();
    final connects = <String>[];
    await h.open(
      prefs: {
        AppPrefs.keyStrapId: 'strap-1',
        AppPrefs.keyStrapName: 'Polar H10',
        AppPrefs.keyHeartRateSource: HeartRateSource.watch.name,
      },
      overrides: [
        watchChannelProvider.overrideWithValue(
          _LinkChannel(_watch(reachable: true)),
        ),
        strapLinkProvider.overrideWithValue(_Counting(strap, connects)),
      ],
    );
    expect(connects, isEmpty, reason: 'the watch alone: no strap link');
    await h.tap(_signal('live'));
    final picker = find.byKey(const Key('heart_source_picker'));
    expect(picker, findsOneWidget);

    await tester.tap(
      find.descendant(of: picker, matching: find.text('Polar H10')),
    );
    await tester.pumpAndSettle();
    final stored = await SettingsRepository(h.db).all();
    expect(stored[AppPrefs.keyHeartRateSource], 'automatic');
    expect(stored[AppPrefs.keyHeartRatePrimary], 'strap');
    expect(connects, ['strap-1']);
  });

  testWidgets('with the watch preferred and sending its heart rate during '
      'lifting, the sheet shows it, the header is green and a strap still '
      'connecting stays out of sight', (tester) async {
    final h = WorkoutHarness(tester);
    final strap = _Strap();
    final channel = _LinkChannel(_watch(reachable: true));
    await h.open(
      prefs: {
        AppPrefs.keyStrapId: 'strap-1',
        AppPrefs.keyStrapName: 'Polar H10',
        AppPrefs.keyHeartRateSource: HeartRateSource.automatic.name,
        AppPrefs.keyHeartRatePrimary: HeartRatePrimary.watch.name,
      },
      overrides: [
        watchChannelProvider.overrideWithValue(channel),
        strapLinkProvider.overrideWithValue(strap),
      ],
    );
    expect(
      _signal('live'),
      findsOneWidget,
      reason: 'the watch is live; a strap still connecting does not grey it',
    );
    channel.hearts.add(WatchHeart(workoutId: h.workoutId, bpm: 104, at: h.now));
    await tester.pumpAndSettle();
    await h.tap(_signal('live'));
    expect(find.text('Using Apple Watch'), findsOneWidget);
    expect(
      find.text('Your sets, the rest timer and heart rate · 104 bpm'),
      findsOneWidget,
    );
    expect(find.text('Connecting…'), findsNothing);
    expect(find.byKey(const ValueKey('device_strap')), findsNothing);

    // The watch's sensor stops: the strap, still being looked for, shows.
    await h.wait(15);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('device_strap')), findsOneWidget);
    expect(find.text('Connecting…'), findsOneWidget);
  });
}

/// [_Strap] that notes each connect.
class _Counting implements StrapLink {
  _Counting(this.inner, this.connects);

  final StrapLink inner;
  final List<String> connects;

  @override
  Stream<StrapEvent> connect(String id) {
    connects.add(id);
    return inner.connect(id);
  }

  @override
  Stream<List<StrapFound>> scan({
    Duration time = const Duration(seconds: 15),
  }) => inner.scan(time: time);
}
