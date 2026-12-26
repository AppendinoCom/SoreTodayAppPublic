# Android

The Flutter app in `app/` builds for Android from the same code as iOS. Application id and namespace:
`com.techcloud.soretoday`; label "Sore Today".

## Toolchain

| What | Version | Where |
|---|---|---|
| Android Gradle Plugin | 9.1.1 | `app/android/settings.gradle.kts` |
| Gradle | 9.3.1 | `app/android/gradle/wrapper/gradle-wrapper.properties` |
| Kotlin Gradle Plugin | 2.4.0 | `app/android/settings.gradle.kts` |
| compileSdk | 37 | `app/android/app/build.gradle.kts` (flutter_local_notifications 23 needs it) |
| targetSdk | Flutter's default (36) | same file |
| minSdk | 26 (Android 8.0) | same file (floor of the health plugin; Health Connect itself needs Android 9+) |
| Java | 17 | `flutter config --jdk-dir` |

Core library desugaring is on (`desugar_jdk_libs`): flutter_local_notifications schedules with `java.time`.

AGP 9.1.0 does not find the API 37 platform (installed as `platforms/android-37.0`); 9.1.1 does. AGP
9.2 would need Gradle 9.4.1.

`flutter doctor -v` must show the Android toolchain. Accept the SDK licences once with
`flutter doctor --android-licenses`.

## Build and run

```bash
scripts/build_android.sh            # debug APK: app/build/app/outputs/flutter-apk/app-debug.apk
scripts/build_android.sh --profile  # profile APK, arm64: starts in a second on an emulator
```

The script is not part of `scripts/verify.sh`, which stays fast. A cold build takes a few minutes; the
first one also lets Gradle install the API 37 platform.

On an emulator or a device:

```bash
cd app && flutter run -d <device id>     # flutter devices lists them
```

or install a built APK with `adb install -r <apk>`. A debug build starts slowly on an emulator (about
20 seconds, the Dart code runs in JIT); use the profile APK to check how the app feels.

Test devices on this machine follow the simulator lock (one running test device at a time, see the
project's session briefs).

## What the Android project carries

- `AndroidManifest.xml`:
  - `POST_NOTIFICATIONS`, asked for when the lifter turns on Settings → Workout reminder or *Track
    with GPS* (after location), or accepts the offer of rest alerts at the end of the first start or
    of a workout. `RECEIVE_BOOT_COMPLETED` and flutter_local_notifications'
    `ScheduledNotificationReceiver` / `ScheduledNotificationBootReceiver`, so the reminders
    (ids 5100–5106, channel `workout_reminder`) and the rest-over notice (id 4001, channel
    `rest_timer`) come and survive a reboot or an update.
  - Reminders are inexact alarms (`AndroidScheduleMode.inexactAllowWhileIdle`), so the app asks for no
    exact-alarm permission and needs no Play Console declaration for one.
  - The end of a rest sounds once (`restEndNotice`, `inAppBeep` in `domain/rest/rest_end_signal.dart`):
    while the app is in front it beeps itself and no notice waits; when it leaves the front the
    rest-over notice is scheduled, and withdrawn when it comes back. Out of front the app still
    beeps the end while it runs, unless the notice already shows. The notice is exact
    (`exactAllowWhileIdle`) only where the system allows it without a permission (Android 11 and
    older, `canScheduleExactNotifications`); on Android 12+ it stays inexact and may come late
    while the app is frozen in the background. Trade-off not taken: `SCHEDULE_EXACT_ALARM` would
    make it on time there, but the lifter must grant it in the system settings (denied by default
    on Android 14) and Play reviews exact-alarm use; `USE_EXACT_ALARM` is for alarm-clock apps only.
  - `<queries>` for `https` links (exercise videos, YouTube), the system file picker
    (`OPEN_DOCUMENT`) and the share sheet (`SEND`). wakelock_plus needs nothing.
- A rest with the timer's sound on keeps the app running with the screen off, so the countdown
  beeps reach a locked phone (`keepsAppAwake`, `RestKeepAwakeService`):
  - `FOREGROUND_SERVICE_MEDIA_PLAYBACK`: the service (type `mediaPlayback`, for the audible timer
    cues) starts from the screen when the rest begins and stops the moment it ends or is skipped. It
    shows an ongoing, silent notification counting the rest down (channel `rest_running`).
  - `WAKE_LOCK`: a partial wake lock for the rest, lapsing on its own a minute after its end.
  - The rest-over notice is then silent: the app beeps the end itself. If the service cannot start,
    the notice keeps its tone.
- GPS tracking of outdoor cardio (`docs/GPS_TRACKING.md`):
  - `ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION`, asked for ("while using the app") only when
    the lifter first turns on *Track with GPS*. An "Approximate" answer is not used for a route.
  - `FOREGROUND_SERVICE` and `FOREGROUND_SERVICE_LOCATION`: while a session records, geolocator's
    `GeolocatorLocationService` (declared in the plugin's manifest with
    `foregroundServiceType="location"`) runs with an ongoing notification ("Recording your route",
    the white `ic_notification`), so recording goes on with the screen off. It starts from the screen,
    which a while-in-use grant allows: **no `ACCESS_BACKGROUND_LOCATION`**. If the system refuses the
    service, the recording carries on while the app is on screen and says so.
  - Fixes every 2 s at high accuracy (fused provider), no distance filter.
  - `health.WRITE_EXERCISE_ROUTE`: the route goes to Health Connect with its workout when the lifter
    allows *Exercise routes* there.
- Health Connect (`android.permission.health.*`). The list in the manifest and what the app asks for
  (`lib/data/health/health_access.dart`) are held together by `test/app/android_manifest_test.dart`:

  | Permission | Used for |
  |---|---|
  | `READ_EXERCISE` | Workouts other apps recorded come in as cardio and count into Strain |
  | `WRITE_EXERCISE` | A finished workout is saved to Health Connect |
  | `WRITE_DISTANCE` | The distance of a finished cardio workout; without it the plugin saves none of that workout |
  | `WRITE_EXERCISE_ROUTE` | The GPS route of an outing, with its workout |
  | `READ_WEIGHT`, `WRITE_WEIGHT` | Body: weigh-ins of a scale in, typed ones out |
  | `READ_BODY_FAT`, `WRITE_BODY_FAT` | Body: body fat of a smart scale in, typed ones out |
  | `READ_LEAN_BODY_MASS` | Body: lean mass of a smart scale |
  | `READ_HEART_RATE` | Heart rate of imported workouts (how hard they were), of the night and the day |
  | `READ_RESTING_HEART_RATE` | Readiness, heart rate zones, biological age |
  | `READ_SLEEP` | Sleep score and stages, bedtime, readiness |
  | `READ_HEART_RATE_VARIABILITY` | Readiness, biomarkers, biological age |
  | `READ_RESPIRATORY_RATE`, `READ_OXYGEN_SATURATION`, `READ_SKIN_TEMPERATURE` | Biomarkers and early warnings in Readiness |
  | `READ_STEPS`, `READ_ACTIVE_CALORIES_BURNED` | Activity on Today |
  | `READ_VO2_MAX` | Biomarkers |
  | `READ_HEALTH_DATA_HISTORY` | Nights older than 30 days, so the normal ranges start with history |

  Why the app asks: `HealthPrivacyActivity` answers Health Connect's
  `ACTION_SHOW_PERMISSIONS_RATIONALE` and the system's `VIEW_PERMISSION_USAGE` with the privacy
  policy in the browser (`https://soretoday.app/privacy#health-data`). Offline it shows the main
  points itself (`res/layout/health_privacy.xml`); `ACCESS_NETWORK_STATE` tells it which.
- Icons: an adaptive launcher icon (white background, the mark as foreground), a monochrome layer for
  Android 13 themed icons, and a white `ic_notification` for the status bar. The Dart code names
  `@drawable/ic_notification`; `res/raw/keep.xml` keeps it when a release build shrinks resources.
- Splash: the mark on `splash_background` (white, as on iOS; the dark theme's page colour in dark
  mode). Android 12+ uses the system splash (`values-v31`), older versions `launch_background.xml`.
- System bars: the app draws edge to edge (`SystemUiMode.edgeToEdge` in `main.dart`); the status and
  navigation bars are see-through and their icons follow the app's theme (`systemBarStyleOf` in
  `lib/app/theme.dart`).

## Release: what whoever publishes the app does

Nothing in the repo holds a key or a password, and nothing should.

1. **Upload key**: a keystore of your own outside the repository. Keep it and its password in a
   password manager; losing it means asking Google to reset the upload key.
2. **`app/android/key.properties`** (ignored by git, as any `*.jks` / `*.keystore`) holds
   `storePassword`, `keyPassword`, `keyAlias` and `storeFile`.
3. **Signing config** in `app/android/app/build.gradle.kts` reads that file. Without it the debug key
   signs, and Google Play refuses the bundle.
4. **Build** the bundle from a clean copy of the commit. Bump `version:` in `pubspec.yaml` for every
   upload (the part after `+` is the version code).
5. **Play Console**: before a wider release fill in the store listing (short and full description in English, the 512×512 icon from
   `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png` scaled down, a
   1024×500 feature graphic, phone screenshots), the privacy policy URL, the data safety form
   (everything stays on the device until the lifter signs in; then training, body weight and
   measurements, profile and the e-mail go to the account, sleep, heart and other wellness data only
   with *Sync health data* on; all of it can be deleted in the app), content rating, target
   audience, and the notification permission use.
   GPS: a **foreground service declaration** for type `location` (use case: user-initiated workout
   tracking; a short video of starting a GPS session and its notification), *Precise location* in the
   data safety form (processed on the device, not sent: routes stay on the phone), and *Exercise
   routes* in the Health Connect declaration. No background-location form: the app does not ask for
   it. See `docs/GPS_TRACKING.md` → Store review.
   Rest timer: a **foreground service declaration** for type `mediaPlayback` (use case: audible
   workout rest-timer cues — countdown beeps while the screen is off, only while a rest runs with the
   timer sound on; a short video of a rest counting down on a locked phone with its notification).
6. **Release checks** the debug build does not cover: run the release build once on a device and
   check that the workout reminder still shows its icon (resource shrinking) and that import, share
   and video links work. Record a GPS walk with the screen off for a few minutes and check the
   notification, the distance and the route. Start a rest with the sound on, lock the phone and check
   the countdown beeps, the ongoing notification and that it disappears when the rest ends.
