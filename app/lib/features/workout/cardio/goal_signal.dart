import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/prefs_provider.dart';
import '../../../domain/rest/beep_audio.dart';
import '../../../domain/rest/rest_timer.dart';
import '../../../domain/settings/app_prefs.dart';
import '../rest/rest_signals.dart';

/// Tells the lifter a free session reached its goal the way the rest
/// timer tells its end: the final beep and the vibration, as their timer
/// settings allow.
void signalGoalReached(WidgetRef ref) {
  final prefs = ref.read(prefsProvider).value ?? const AppPrefs();
  final signals = ref.read(restSignalsProvider);
  if (prefs.timerBeep != TimerBeep.off) {
    final audio = beepAudioFor(lowerOthers: prefs.timerLowersAudio);
    unawaited(signals.beep(RestBeep.end, audio));
  }
  if (prefs.timerVibration) unawaited(signals.vibrate());
}
