import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/watch/watch_channel.dart';
import 'package:soretoday/domain/watch/watch_event.dart';
import 'package:soretoday/domain/watch/watch_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('test/watch');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return switch (call.method) {
            'takeEvents' => [
              jsonEncode({
                'v': 1,
                'id': 'e1',
                'at': '2026-12-09T17:00:00Z',
                'kind': 'startRequested',
              }),
              'not json',
              jsonEncode({'v': 9, 'kind': 'startRequested'}),
            ],
            'startWatchApp' => true,
            _ => null,
          };
        });
  });

  test('takes the events it can read, oldest first', () async {
    final events = await WatchChannel(
      channel: channel,
      isSupported: true,
    ).takeEvents();
    expect(events, [isA<StartRequested>()]);
  });

  test('sends the state as JSON', () async {
    await WatchChannel(
      channel: channel,
      isSupported: true,
    ).sendState(WatchState(sentAt: DateTime.utc(2026, 12, 9)));
    final sent = jsonDecode(calls.single.arguments as String) as Map;
    expect(sent['type'], 'state');
    expect(sent['workout'], isNull);
  });

  test("passes on the watch's own heart rate, dropping what it cannot "
      'read', () async {
    final link = WatchChannel(channel: channel, isSupported: true);
    final hearts = <int>[];
    final sub = link.heart.listen((h) => hearts.add(h.bpm));
    Future<void> arrive(Object? arguments) => TestDefaultBinaryMessengerBinding
        .instance
        .defaultBinaryMessenger
        .handlePlatformMessage(
          channel.name,
          channel.codec.encodeMethodCall(MethodCall('heart', arguments)),
          (_) {},
        );
    await arrive('not json');
    await arrive(
      jsonEncode({'workoutId': 'w1', 'at': '2026-12-16T09:28:00Z', 'hr': 104}),
    );
    await Future<void>.delayed(Duration.zero);
    expect(hearts, [104]);
    await sub.cancel();
  });

  test('does nothing where there is no watch link', () async {
    final link = WatchChannel(channel: channel, isSupported: false);
    expect(await link.takeEvents(), isEmpty);
    expect(await link.startWatchApp(), isFalse);
    expect(calls, isEmpty);
  });

  test('a phone without the native layer is no error', () async {
    const missing = MethodChannel('test/none');
    final link = WatchChannel(channel: missing, isSupported: true);
    expect(await link.takeEvents(), isEmpty);
    expect(await link.startWatchApp(), isFalse);
  });
}
