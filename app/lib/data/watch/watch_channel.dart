import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/watch/watch_event.dart';
import '../../domain/watch/watch_heart.dart';
import '../../domain/watch/watch_link_facts.dart';
import '../../domain/watch/watch_live.dart';
import '../../domain/watch/watch_view.dart';

/// The phone's side of the Apple Watch link: a native Swift layer
/// (ios/Runner/Watch) behind a platform channel. It holds the watch's
/// events in a queue file until they are taken, so events that arrive
/// while the Flutter engine is not running wait for the next start.
///
/// On anything but iOS every call does nothing.
class WatchChannel {
  WatchChannel({MethodChannel? channel, bool? isSupported})
    : _channel = channel ?? const MethodChannel('soretoday/watch'),
      _isSupported =
          isSupported ??
          (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);

  final MethodChannel _channel;
  final bool _isSupported;
  final _arrived = StreamController<void>.broadcast();
  final _live = StreamController<WatchLive>.broadcast();
  final _heart = StreamController<WatchHeart>.broadcast();
  final _link = StreamController<WatchLinkFacts>.broadcast();
  bool _listening = false;

  /// Fires when the watch sent events; take them with [takeEvents].
  Stream<void> get eventsArrived {
    _listen();
    return _arrived.stream;
  }

  /// The watch's live readings during a cardio session (P1).
  Stream<WatchLive> get live {
    _listen();
    return _live.stream;
  }

  /// The watch's own heart rate in any part of a workout, strength too.
  Stream<WatchHeart> get heart {
    _listen();
    return _heart.stream;
  }

  /// What the phone knows of the watch each time it changes (paired,
  /// app installed, reachable, the workout mirrored), and when something
  /// came from it after a quiet while.
  Stream<WatchLinkFacts> get linkChanges {
    _listen();
    return _link.stream;
  }

  /// What the phone knows of the watch now; `null` without a native
  /// layer (not iOS, tests, an old build).
  Future<WatchLinkFacts?> linkStatus() async {
    if (!_isSupported) return null;
    return _decodeFacts(
      await _guard(() => _channel.invokeMethod<String>('linkStatus')),
    );
  }

  static WatchLinkFacts? _decodeFacts(Object? text) {
    if (text is! String) return null;
    try {
      final json = jsonDecode(text);
      return json is Map<String, Object?>
          ? WatchLinkFacts.fromJson(json)
          : null;
    } on FormatException {
      return null;
    }
  }

  void _listen() {
    if (!_isSupported || _listening) return;
    _listening = true;
    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'eventsAvailable':
          _arrived.add(null);
        case 'linkChanged':
          if (_decodeFacts(call.arguments) case final facts?) {
            _link.add(facts);
          }
        case 'live':
          if (_decodeLive(call.arguments) case final reading?) {
            _live.add(reading);
          }
        case 'heart':
          if (_decodeJson(call.arguments) case final json?) {
            if (WatchHeart.fromJson(json) case final heart?) _heart.add(heart);
          }
      }
    });
  }

  /// Asks the watch's cardio session to move on, pause, go on or end.
  Future<void> sendControl(WatchControl control) async {
    if (!_isSupported) return;
    await _guard(
      () => _channel.invokeMethod<void>('sendControl', control.name),
    );
  }

  /// Forwards a strap reading to the watch while it runs a workout (§4):
  /// the watch shows and counts it instead of its own.
  Future<void> sendStrap(int bpm, String name) async {
    if (!_isSupported) return;
    await _guard(
      () => _channel.invokeMethod<void>(
        'sendStrap',
        jsonEncode({'bpm': bpm, 'name': name}),
      ),
    );
  }

  static WatchLive? _decodeLive(Object? text) => switch (_decodeJson(text)) {
    final json? => WatchLive.fromJson(json),
    null => null,
  };

  static Map<String, Object?>? _decodeJson(Object? text) {
    if (text is! String) return null;
    try {
      final json = jsonDecode(text);
      return json is Map<String, Object?> ? json : null;
    } on FormatException {
      return null;
    }
  }

  /// Sends what the watch shows. The latest state wins.
  Future<void> sendState(WatchState state) async {
    if (!_isSupported) return;
    await _guard(
      () =>
          _channel.invokeMethod<void>('sendState', jsonEncode(state.toJson())),
    );
  }

  /// The events waiting, oldest first; they leave the queue. Events this
  /// app cannot read are dropped.
  Future<List<WatchEvent>> takeEvents() async {
    if (!_isSupported) return const [];
    final raw = await _guard(
      () => _channel.invokeListMethod<String>('takeEvents'),
    );
    return [for (final text in raw ?? const <String>[]) ?_decode(text)];
  }

  /// Opens the watch app for the workout that just started on the phone
  /// (`HKHealthStore.startWatchApp`). Whether the watch could be asked.
  Future<bool> startWatchApp() async {
    if (!_isSupported) return false;
    return await _guard(() => _channel.invokeMethod<bool>('startWatchApp')) ??
        false;
  }

  static WatchEvent? _decode(String text) {
    try {
      final json = jsonDecode(text);
      return json is Map<String, Object?> ? WatchEvent.fromJson(json) : null;
    } on FormatException {
      return null;
    }
  }

  /// A phone without the native layer (tests, an old build) is no error.
  static Future<T?> _guard<T>(Future<T?> Function() call) async {
    try {
      return await call();
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
