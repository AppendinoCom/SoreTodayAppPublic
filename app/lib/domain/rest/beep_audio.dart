import 'beep_wave.dart';
import 'rest_timer.dart';

/// What the iOS audio session of a timer sound allows besides playing.
enum IosBeepOption {
  /// Plays alongside other apps' audio instead of stopping it.
  mixWithOthers,

  /// Lowers other apps' audio while the session is active.
  duckOthers,
}

/// The Android audio focus a timer sound asks for.
enum AndroidBeepFocus {
  /// No request: other apps hear nothing of the beep and keep playing as
  /// they are.
  none,

  /// `AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK`: others lower their volume for a
  /// moment and come back when the focus is abandoned.
  transientMayDuck,
}

/// How a timer sound shares the speaker with other apps' audio. Whatever
/// the choice, it never stops or pauses them: that is not a setting.
class BeepAudio {
  const BeepAudio._({
    required this.lowersOthers,
    required this.iosOptions,
    required this.androidFocus,
  });

  /// The beep plays over other audio at its own volume.
  static const mix = BeepAudio._(
    lowersOthers: false,
    iosOptions: {IosBeepOption.mixWithOthers},
    androidFocus: AndroidBeepFocus.none,
  );

  /// Other audio is lowered while the beeps play.
  static const duck = BeepAudio._(
    lowersOthers: true,
    iosOptions: {IosBeepOption.mixWithOthers, IosBeepOption.duckOthers},
    androidFocus: AndroidBeepFocus.transientMayDuck,
  );

  final bool lowersOthers;

  /// Options of the iOS `playback` session; always mixing.
  final Set<IosBeepOption> iosOptions;
  final AndroidBeepFocus androidFocus;

  @override
  String toString() => lowersOthers ? 'BeepAudio.duck' : 'BeepAudio.mix';
}

/// The audio set-up for a timer sound when the lifter [lowerOthers] or not.
BeepAudio beepAudioFor({required bool lowerOthers}) =>
    lowerOthers ? BeepAudio.duck : BeepAudio.mix;

/// How long the audio session outlives a beep. Longer than the gap between
/// two countdown beeps (a second, give or take the timer's tick), so a run
/// of them lowers other audio once instead of pumping it between beeps.
const beepLinger = Duration(milliseconds: 1300);

/// How long after [beep] starts the session may be given back.
Duration holdFor(RestBeep beep) {
  final (_, milliseconds) = beepTone(beep);
  return Duration(milliseconds: milliseconds) + beepLinger;
}
