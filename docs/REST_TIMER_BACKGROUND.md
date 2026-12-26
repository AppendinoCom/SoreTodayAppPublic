# Rest timer with the screen off

A rest with the timer's sound on keeps the app running until the rest ends,
so its countdown beeps reach a locked phone (`keepsAppAwake` in
`app/lib/domain/rest/rest_end_signal.dart`, `RestKeepAwake` in
`app/lib/features/workout/rest/rest_keep_awake.dart`). Nothing runs between
rests: the hold starts with a rest (after a set, the Rest button, the watch)
and stops the moment the rest ends, is skipped or the workout ends.

| | iOS | Android |
|---|---|---|
| How | Background mode `audio`: a loop of silence in the `playback` session, mixed with other audio, under the beeps | Foreground service `RestKeepAwakeService`, type `mediaPlayback`, ongoing silent notification counting down, partial wake lock |
| Beeps out of front | All of them, as in front | All of them, as in front |
| Silent switch | Does not mute the beeps (playback session) | — |
| Rest-over notice | Silent stand-in (the app beeps the end) | Silent stand-in |
| If the hold fails | The notice plays the end tone, as before | The notice plays the end tone, as before |

On Android the notice also follows the front (see `docs/ANDROID.md`): none
waits while the app is in front, it is scheduled when the app leaves and
withdrawn when it comes back. Kept awake, that notice is silent and the app
beeps the end itself even if the notice already shows; if the hold failed,
the notice keeps its tone and the app skips its own end once the notice
showed. Either way the end sounds once.

With the sound off nothing is held: the notice comes silently, and only the
vibration (Android) and the watch's haptic mark the end.

## Store review

- **App Store**: the `audio` background mode is used for audible timer cues
  the lifter turns on. Review notes: "The rest timer plays countdown beeps
  while the phone is locked. Background audio runs only while a rest counts
  down with the timer sound on, and stops when the rest ends." Apple rejects
  apps that play silence only to stay awake; the loop never runs without the
  beeps it carries.
- **Google Play**: declare the `mediaPlayback` foreground service (use case:
  audible workout rest-timer cues while the screen is off, with a short video
  of a rest on a locked phone and its notification).

## Checked only on a device

- That the countdown and the end beep sound on a locked iPhone and Android
  phone, with music playing and without.
- That "lower other audio" still lowers music for the beeps and brings it back
  afterwards on iOS: while the loop runs the session cannot be deactivated, so
  the app switches ducking off by setting the session's options again.
- That the Android notification disappears when the rest ends or is skipped.
