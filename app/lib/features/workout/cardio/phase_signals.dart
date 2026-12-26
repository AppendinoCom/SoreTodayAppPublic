import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/prefs_provider.dart';
import '../../../domain/cardio/phase_cues.dart';
import '../../../domain/cardio/phase_haptics.dart';
import '../../../domain/rest/beep_audio.dart';
import '../../../domain/rest/rest_timer.dart';
import '../../../domain/settings/app_prefs.dart';
import '../rest/rest_signals.dart';

/// Plays a haptic pattern on the phone; replaced in tests.
abstract class PhaseHaptics {
  Future<void> play(List<HapticPulse> pattern);
}

final phaseHapticsProvider = Provider<PhaseHaptics>(
  (ref) => const DevicePhaseHaptics(),
);

class DevicePhaseHaptics implements PhaseHaptics {
  const DevicePhaseHaptics();

  @override
  Future<void> play(List<HapticPulse> pattern) async {
    try {
      for (final pulse in pattern) {
        if (pulse.afterMs > 0) {
          await Future<void>.delayed(Duration(milliseconds: pulse.afterMs));
        }
        await switch (pulse.strength) {
          HapticStrength.light => HapticFeedback.lightImpact(),
          HapticStrength.heavy => HapticFeedback.heavyImpact(),
          HapticStrength.long => HapticFeedback.vibrate(),
        };
      }
    } on Object {
      // A missing haptic engine must never get in the way of the session.
    }
  }
}

/// Tells [cue] on the phone the way the settings say: the pattern when
/// phase haptics are on, the timer's beep when phase cues are on and the
/// timer's sound is not off.
void signalPhaseCue(WidgetRef ref, PhaseCue cue) {
  final prefs = ref.read(prefsProvider).value ?? const AppPrefs();
  final changed = cue is PhaseChanged;
  if (prefs.phaseHaptics) {
    unawaited(
      ref
          .read(phaseHapticsProvider)
          .play(changed ? phaseChangePattern : phaseCountdownPattern),
    );
  }
  if (prefs.phaseCues && prefs.timerBeep != TimerBeep.off) {
    final audio = beepAudioFor(lowerOthers: prefs.timerLowersAudio);
    unawaited(
      ref
          .read(restSignalsProvider)
          .beep(changed ? RestBeep.end : RestBeep.lastTick, audio),
    );
  }
}
