import 'dart:async';

import '../../../domain/rest/beep_audio.dart';

/// The platform's audio session or focus, as the timer sounds need it.
abstract class AudioFocusPort {
  /// Sets the session up for [audio] and makes it active.
  Future<void> take(BeepAudio audio);

  /// Ends what [take] started and tells other apps they may carry on.
  Future<void> give(BeepAudio audio);
}

/// Keeps the audio session of the timer sounds active from the first beep
/// of a run to a moment after its last, so other audio is lowered (when
/// the lifter wants it lowered) once for the whole countdown and comes
/// back right after it.
class BeepFocus {
  BeepFocus(this._port);

  final AudioFocusPort _port;
  BeepAudio? _held;
  Timer? _release;

  /// Plays a sound with [audio] taken, and gives it back [hold] later
  /// unless another sound comes first.
  Future<void> around(
    BeepAudio audio,
    Duration hold,
    Future<void> Function() play,
  ) async {
    _release?.cancel();
    _release = Timer(hold, () => unawaited(_giveBack()));
    final held = _held;
    if (held != audio) {
      _held = audio;
      if (held != null) await _port.give(held);
      await _port.take(audio);
    }
    await play();
  }

  /// Gives the session back now, as when the app closes.
  Future<void> dispose() async {
    _release?.cancel();
    await _giveBack();
  }

  Future<void> _giveBack() async {
    _release = null;
    final held = _held;
    if (held == null) return;
    _held = null;
    await _port.give(held);
  }
}
