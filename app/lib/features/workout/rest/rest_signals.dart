import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../domain/rest/beep_audio.dart';
import '../../../domain/rest/beep_wave.dart';
import '../../../domain/rest/rest_timer.dart';
import 'beep_focus.dart';
import 'rest_keep_awake.dart';
import 'session_audio_focus.dart';

/// How the rest timer reaches the lifter: sound, vibration and, while the
/// app is in the background, a notification.
abstract class RestSignals {
  /// Plays [beep]; [audio] says whether other apps' audio is lowered
  /// meanwhile. It is never stopped or paused.
  Future<void> beep(RestBeep beep, BeepAudio audio);

  Future<void> vibrate();

  /// Has the system tell the lifter at [at] that the rest is over, in case
  /// the app is not in front then (locked phone, another app), with the
  /// end tone when [withSound]. In front it stays silent: the app beeps
  /// itself. Replaces an earlier request.
  Future<void> scheduleDone({
    required DateTime at,
    required String title,
    required String body,
    required bool withSound,
  });

  /// Whether the scheduled notification sounds the end of a rest on time
  /// when the app is not in front (iOS; Android only where exact alarms
  /// are allowed); the app then plays nothing of its own there
  /// (`inAppBeep`).
  bool get systemSoundsEnd;

  /// Whether the notification keeps quiet while the app is in front (iOS).
  /// Where it does not (Android), it is scheduled only while the app is
  /// out of front (`restEndNotice`).
  bool get silentInFront;

  /// Whether the notification for the end of the rest is showing already,
  /// so the app does not sound the end a second time.
  Future<bool> doneShown();

  Future<void> cancelDone();

  /// Whether this platform can keep the app running through a rest with
  /// the screen off ([keepAwake]): iOS and Android.
  bool get canKeepAwake;

  /// Keeps the app running until [letSleep], at the latest a moment after
  /// [until], so its own beeps sound with the screen off. Called again
  /// when the rest changes. Returns whether it holds; when not, the
  /// system notice has to sound the end itself.
  Future<bool> keepAwake({
    required DateTime until,
    required String title,
    required String body,
  });

  /// Ends what [keepAwake] started. Harmless when nothing runs.
  Future<void> letSleep();
}

final restSignalsProvider = Provider<RestSignals>((ref) {
  final signals = DeviceRestSignals();
  ref.onDispose(signals.dispose);
  return signals;
});

/// The real thing. Every call swallows its failures: a missing permission
/// or sound must never get in the way of logging a workout.
class DeviceRestSignals implements RestSignals {
  static const _notificationId = 4001;
  static const _channelId = 'rest_timer';

  /// Android fixes a channel's sound when it is made: a quiet one for a
  /// timer without sound.
  static const _silentChannelId = 'rest_timer_silent';

  /// The end tone the notification plays on iOS, written where
  /// `UNNotificationSound(named:)` looks: `Library/Sounds` of the app's
  /// container (a 16-bit PCM WAV under 30 s, as the system requires).
  static const _endSoundName = 'rest-end.wav';

  final _notifications = FlutterLocalNotificationsPlugin();
  AudioPlayer? _player;
  final _sounds = <RestBeep, String>{};
  Future<bool>? _notificationsReady;

  final _audioFocus = SessionAudioFocus();
  late final _focus = BeepFocus(_audioFocus);
  late final _awake = RestKeepAwake(_audioFocus);

  @override
  Future<void> beep(RestBeep beep, BeepAudio audio) => _quietly(() async {
    final file = await _soundFile(beep);
    await _focus.around(audio, holdFor(beep), () async {
      final player = _player ??= AudioPlayer();
      await player.play(
        DeviceFileSource(file),
        ctx: playerContext(audio),
        mode: PlayerMode.lowLatency,
      );
    });
  });

  /// The tone of [beep] as a file: the players cannot take bytes on iOS.
  Future<String> _soundFile(RestBeep beep) async {
    final known = _sounds[beep];
    if (known != null) return known;
    final (hertz, milliseconds) = beepTone(beep);
    final folder = await getTemporaryDirectory();
    final file = File('${folder.path}/rest-${beep.name}.wav');
    await file.writeAsBytes(
      sineWav(hertz: hertz, milliseconds: milliseconds),
      flush: true,
    );
    return _sounds[beep] = file.path;
  }

  /// Whether Android lets the notice come at the exact moment. Only where
  /// the system allows it without asking (Android 11 and older): the app
  /// does not declare the exact-alarm permission, which Android 12 and
  /// newer would make the lifter grant in the system settings.
  bool _exactAlarms = false;

  @override
  bool get systemSoundsEnd => Platform.isIOS || _exactAlarms;

  @override
  bool get silentInFront => Platform.isIOS;

  @override
  Future<bool> doneShown() async {
    if (!Platform.isAndroid || _notificationsReady == null) return false;
    try {
      final shown = await _notifications.getActiveNotifications();
      return shown.any((notice) => notice.id == _notificationId);
    } on Object {
      return false;
    }
  }

  @override
  bool get canKeepAwake => Platform.isIOS || Platform.isAndroid;

  @override
  Future<bool> keepAwake({
    required DateTime until,
    required String title,
    required String body,
  }) async {
    try {
      return await _awake.hold(until: until, title: title, body: body);
    } on Object {
      return false;
    }
  }

  @override
  Future<void> letSleep() => _quietly(_awake.release);

  @override
  Future<void> vibrate() => _quietly(() async {
    await HapticFeedback.vibrate();
    await Future<void>.delayed(const Duration(milliseconds: 180));
    await HapticFeedback.heavyImpact();
  });

  @override
  Future<void> scheduleDone({
    required DateTime at,
    required String title,
    required String body,
    required bool withSound,
  }) => _quietly(() async {
    if (!await (_notificationsReady ??= _prepareNotifications())) return;
    await _notifications.zonedSchedule(
      id: _notificationId,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(at, tz.UTC),
      notificationDetails: NotificationDetails(
        iOS: DarwinNotificationDetails(
          // Played by the system when the app is not in front; in front
          // the app beeps itself (presentSound off).
          sound: withSound ? _endSoundName : null,
          presentAlert: false,
          presentBanner: false,
          presentList: false,
          presentSound: false,
          interruptionLevel: InterruptionLevel.timeSensitive,
        ),
        android: AndroidNotificationDetails(
          withSound ? _channelId : _silentChannelId,
          title,
          playSound: withSound,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.alarm,
        ),
      ),
      androidScheduleMode: _exactAlarms
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  });

  @override
  Future<void> cancelDone() => _quietly(() async {
    if (_notificationsReady == null) return;
    await _notifications.cancel(id: _notificationId);
  });

  /// Sets the plugin up. It never asks for permission: that question
  /// comes at a calm moment (`offerRestAlerts`), not in the middle of
  /// logging a set. Without permission the system drops the notification.
  Future<bool> _prepareNotifications() async {
    await _notifications.initialize(
      settings: const InitializationSettings(
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        android: AndroidInitializationSettings('@drawable/ic_notification'),
      ),
    );
    if (Platform.isIOS) await _writeEndSound();
    if (Platform.isAndroid) await _checkExactAlarms();
    return true;
  }

  Future<void> _checkExactAlarms() => _quietly(() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    _exactAlarms = await android?.canScheduleExactNotifications() ?? false;
  });

  /// Puts the end tone where the system finds a notification's sound. If
  /// it cannot, the notification still comes, without it.
  Future<void> _writeEndSound() => _quietly(() async {
    final library = await getLibraryDirectory();
    final file = File('${library.path}/Sounds/$_endSoundName');
    await file.parent.create(recursive: true);
    final (hertz, milliseconds) = beepTone(RestBeep.end);
    await file.writeAsBytes(
      sineWav(hertz: hertz, milliseconds: milliseconds),
      flush: true,
    );
  });

  Future<void> dispose() => _quietly(() async {
    await _awake.release();
    await _focus.dispose();
    await _player?.dispose();
  });

  Future<void> _quietly(Future<void> Function() act) async {
    try {
      await act();
    } on Object {
      // Not worth interrupting a workout for.
    }
  }
}
