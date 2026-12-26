import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/live_activity/live_activity_channel.dart';
import '../../../data/providers.dart';
import '../../../domain/live_activity/lock_screen_rest.dart';
import 'rest_timer_controller.dart';

final liveActivityChannelProvider = Provider((ref) => LiveActivityChannel());

/// Keeps the rest on the lock screen in step with the rest timer: a rest
/// started, made longer or shorter, skipped, run out or ended by the next
/// set reaches the workout's Live Activity at once. Each rest goes out
/// once; the activity counts it down by itself.
void keepRestOnLockScreen(ProviderContainer container) {
  final channel = container.read(liveActivityChannelProvider);
  final clock = container.read(clockProvider);
  LockScreenRest? sent;
  container.listen(restTimerProvider, (previous, next) {
    final rest = lockScreenRestOf(next?.timer, now: clock());
    if (rest == sent) return;
    sent = rest;
    unawaited(channel.sendRest(rest));
  });
}
