import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../../domain/rest/beep_audio.dart';
import '../../../domain/rest/beep_wave.dart';
import 'session_audio_focus.dart';

/// Keeps the app running through a rest with the screen off, so the
/// countdown beeps reach the lifter on a locked phone. Only while a rest
/// runs with the timer's sound on (`keepsAppAwake`), never between rests.
///
/// iOS: a loop of silence played in the `playback` session (the "audio"
/// background mode), mixed with other apps' audio, never lowering it. The
/// beeps play in the same session, which the silent switch does not mute.
/// Android: a foreground service of type `mediaPlayback`
/// (`RestKeepAwakeService`) with an ongoing, silent notification counting
/// the rest down, and a partial wake lock that ends with the rest.
class RestKeepAwake {
  RestKeepAwake(this._focus);

  static const _channel = MethodChannel('soretoday/rest_keep_awake');

  final SessionAudioFocus _focus;
  AudioPlayer? _loop;
  bool _looping = false;

  /// Starts the hold, or moves it to [until]. Returns whether it holds.
  Future<bool> hold({
    required DateTime until,
    required String title,
    required String body,
  }) async {
    if (Platform.isAndroid) {
      final held = await _channel.invokeMethod<bool>('hold', {
        'until': until.millisecondsSinceEpoch,
        'title': title,
        'body': body,
      });
      return held ?? false;
    }
    if (!Platform.isIOS) return false;
    if (_looping) return true;
    final loop = _loop ??= AudioPlayer();
    await loop.setReleaseMode(ReleaseMode.loop);
    _focus.keepActive = true;
    await loop.play(
      DeviceFileSource(await _silence()),
      ctx: playerContext(BeepAudio.mix),
    );
    _looping = true;
    return true;
  }

  /// Ends the hold. The app may be suspended again from here on.
  Future<void> release() async {
    if (Platform.isAndroid) {
      await _channel.invokeMethod<void>('release');
      return;
    }
    _focus.keepActive = false;
    if (!_looping) return;
    _looping = false;
    await _loop?.stop();
  }

  Future<String> _silence() async {
    final folder = await getTemporaryDirectory();
    final file = File('${folder.path}/rest-silence.wav');
    if (!file.existsSync()) await file.writeAsBytes(silentWav(), flush: true);
    return file.path;
  }
}
