import '../settings/app_prefs.dart';
import 'rest_timer.dart';

/// The system notification that ends a rest while the app is not in
/// front. iOS suspends the app soon after the phone is locked or another
/// app comes up: its own timer and player stop, so the end of the rest is
/// a notification scheduled for [at] when the rest starts, scheduled again
/// whenever it changes and withdrawn when it stops.
class RestEndNotice {
  const RestEndNotice({required this.at, required this.withSound});

  final DateTime at;

  /// Whether it plays the end tone: as the timer sound setting says. Off
  /// means a silent notice, the same as the app keeps quiet in front.
  final bool withSound;

  @override
  bool operator ==(Object other) =>
      other is RestEndNotice && other.at == at && other.withSound == withSound;

  @override
  int get hashCode => Object.hash(at, withSound);

  @override
  String toString() => 'RestEndNotice($at, sound: $withSound)';
}

/// Whether a rest keeps the app running while the screen is off or
/// another app is in front, so its own countdown beeps reach the lifter
/// there too: only while the timer runs with its sound on. iOS keeps the
/// app running for its audio (a silent loop under the beeps), Android for
/// a foreground service with an ongoing rest notification. Both stop the
/// moment the rest ends or is skipped; nothing runs between rests.
bool keepsAppAwake(AppPrefs prefs) =>
    prefs.timerEnabled && prefs.timerBeep != TimerBeep.off;

/// The notice that ends [timer] under [prefs], or `null` when none should
/// wait now. Where a notice keeps quiet while the app is in front
/// ([silentInFront], iOS) it is always scheduled. Where it would sound and
/// show there too (Android) the app ends the rest itself while in front,
/// so the notice waits only while the app is out of front ([isInFront]
/// false): it is scheduled when the app leaves the front and withdrawn
/// when it comes back. While the app is kept running for the rest
/// ([appAwake]) it beeps the end itself, so the notice is a silent
/// stand-in. Either way the end sounds once.
RestEndNotice? restEndNotice(
  RestTimer timer,
  AppPrefs prefs, {
  bool isInFront = false,
  bool silentInFront = true,
  bool appAwake = false,
}) {
  if (isInFront && !silentInFront) return null;
  return RestEndNotice(
    at: timer.endsAt,
    withSound: prefs.timerBeep != TimerBeep.off && !appAwake,
  );
}

/// The beep the app plays itself when [secondsLeft] remain. In front it
/// plays the countdown [setting] asks for. Out of front, where the system
/// sounds the end on time ([systemSoundsEnd]: iOS, and Android where exact
/// alarms are allowed), it plays nothing: the app may be suspended any
/// moment, and a beep of its own would only double the notification's.
/// Where the system's notice may come late (Android's inexact alarm) it
/// goes on as in front, as far as the system lets the app run, except the
/// end once the notice already showed ([noticeShown]): the end sounds
/// once, whichever comes first. While the app is kept running for the
/// rest ([appAwake]) it beeps as in front everywhere: the notice is then
/// silent, so the app's end is the only one.
RestBeep? inAppBeep(
  TimerBeep setting,
  int secondsLeft, {
  required bool isInFront,
  required bool systemSoundsEnd,
  bool noticeShown = false,
  bool appAwake = false,
}) {
  final beep = beepFor(setting, secondsLeft);
  if (isInFront || appAwake) return beep;
  if (systemSoundsEnd) return null;
  if (beep == RestBeep.end && noticeShown) return null;
  return beep;
}

/// Whether a rest that ran out withdraws its system notice at once. Only
/// in front, where the notice was silent anyway. Out of front the notice
/// is the sound the lifter hears, and the app may still be running there
/// (a workout mirrored from the watch, GPS): withdrawing it the moment the
/// rest is over cut it off before or as it sounded. It is withdrawn when
/// the app comes back instead.
bool withdrawsNoticeAtEnd({required bool isInFront}) => isInFront;
