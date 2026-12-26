import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/live_activity/lock_screen_rest.dart';

/// The phone's link to the workout's Live Activity beyond what the watch
/// state carries: the rest that runs (ios/Runner/AppDelegate.swift).
///
/// On anything but iOS every call does nothing.
class LiveActivityChannel {
  LiveActivityChannel({MethodChannel? channel, bool? isSupported})
    : _channel = channel ?? const MethodChannel('soretoday/live_activity'),
      _isSupported =
          isSupported ??
          (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);

  final MethodChannel _channel;
  final bool _isSupported;

  /// The rest to count down, or `null`: none runs.
  Future<void> sendRest(LockScreenRest? rest) async {
    if (!_isSupported) return;
    try {
      await _channel.invokeMethod<void>(
        'rest',
        rest == null ? null : jsonEncode(rest.toJson()),
      );
    } on MissingPluginException {
      // A phone without the native layer (an old build) is no error.
    } on PlatformException {
      // Nor is an activity iOS would not update.
    }
  }
}
