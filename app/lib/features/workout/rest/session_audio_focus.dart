import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:audioplayers/audioplayers.dart' as players;

import '../../../domain/rest/beep_audio.dart';
import 'beep_focus.dart';

/// The iOS audio session and the Android audio focus of the timer sounds.
///
/// iOS: a `playback` session that always mixes with other apps, ducking
/// them only for [BeepAudio.duck], deactivated with
/// `notifyOthersOnDeactivation` once the sounds are over.
/// Android: no focus request at all for [BeepAudio.mix]; a transient
/// "may duck" request for [BeepAudio.duck], abandoned once the sounds are
/// over. Neither ever pauses or stops other apps.
class SessionAudioFocus implements AudioFocusPort {
  /// iOS: the session stays active while the silent loop of a rest runs
  /// (`RestKeepAwake`); deactivating it would stop the loop, and the app
  /// with it. Giving the beeps' session back then only stops lowering
  /// other audio.
  bool keepActive = false;

  @override
  Future<void> take(BeepAudio audio) async {
    final session = await AudioSession.instance;
    await session.configure(_configuration(audio));
    if (_needsActivation(audio)) await session.setActive(true);
  }

  @override
  Future<void> give(BeepAudio audio) async {
    if (!_needsActivation(audio)) return;
    final session = await AudioSession.instance;
    if (Platform.isIOS && keepActive) {
      await session.configure(_configuration(BeepAudio.mix));
      return;
    }
    await session.setActive(
      false,
      avAudioSessionSetActiveOptions:
          AVAudioSessionSetActiveOptions.notifyOthersOnDeactivation,
    );
  }

  /// On Android activating means asking for focus, which only ducking
  /// needs.
  bool _needsActivation(BeepAudio audio) =>
      Platform.isIOS || audio.androidFocus != AndroidBeepFocus.none;

  static AudioSessionConfiguration _configuration(BeepAudio audio) {
    var options = AVAudioSessionCategoryOptions.none;
    for (final option in audio.iosOptions) {
      options = options | _iosOption(option);
    }
    return AudioSessionConfiguration(
      avAudioSessionCategory: AVAudioSessionCategory.playback,
      avAudioSessionCategoryOptions: options,
      avAudioSessionMode: AVAudioSessionMode.defaultMode,
      androidAudioAttributes: const AndroidAudioAttributes(
        contentType: AndroidAudioContentType.sonification,
        usage: AndroidAudioUsage.assistanceSonification,
      ),
      androidAudioFocusGainType: AndroidAudioFocusGainType.gainTransientMayDuck,
      androidWillPauseWhenDucked: false,
    );
  }

  static AVAudioSessionCategoryOptions _iosOption(IosBeepOption option) =>
      switch (option) {
        IosBeepOption.mixWithOthers =>
          AVAudioSessionCategoryOptions.mixWithOthers,
        IosBeepOption.duckOthers => AVAudioSessionCategoryOptions.duckOthers,
      };
}

/// The player's own context for a beep. It must match the session above:
/// on iOS the player sets the session category again before it plays.
/// On Android the player never asks for focus; [SessionAudioFocus] does.
players.AudioContext playerContext(BeepAudio audio) => players.AudioContext(
  iOS: players.AudioContextIOS(
    category: players.AVAudioSessionCategory.playback,
    options: {
      for (final option in audio.iosOptions)
        switch (option) {
          IosBeepOption.mixWithOthers =>
            players.AVAudioSessionOptions.mixWithOthers,
          IosBeepOption.duckOthers => players.AVAudioSessionOptions.duckOthers,
        },
    },
  ),
  android: const players.AudioContextAndroid(
    contentType: players.AndroidContentType.sonification,
    usageType: players.AndroidUsageType.assistanceSonification,
    audioFocus: players.AndroidAudioFocus.none,
  ),
);
