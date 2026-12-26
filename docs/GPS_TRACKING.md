# GPS tracking of outdoor cardio

Outdoor run, walk, outdoor ride and hike can be recorded with GPS. Everything else (machines, swims,
other activities) is logged as before.

## What the lifter sees

- **Planned or free**: the same recording runs for a suggested session and for one the lifter starts
  under *Cardio → Choose activity* (an open session, or towards a time or distance goal). A free
  session's distance goal is reached when GPS has covered it; the session goes on until *Finish*.

- **Before the start** the segment panel of an outdoor session shows *Track with GPS* (remembered per
  modality in the device-only setting `gps`) with one line of why. Turning it on the first time asks
  for location **while using the app**; nothing is asked or read before that.
- **Refused access** gives a clear line and a way out:
  - denied → *Open Settings* or *Log by hand*;
  - approximate only (iOS Precise Location off, Android "Approximate") → not used for a route, same
    two buttons;
  - Location Services off → same;
  - the phone refuses recording with the screen locked (no background mode, foreground service not
    allowed) → the recording goes on while the app is on screen, with a note and *Log by hand*;
  - access taken away mid-session → a note; what was recorded is kept.
- **While it records**: distance, moving time, current and average pace (speed on a ride), climb, the
  signal state (waiting, weak, auto-paused) and the planned segment with its time or **distance to go**.
  A segment by distance ends when GPS has covered it; a timed one ends on time as before. Pause and
  resume by hand pause both; auto-pause (on by default, a switch under *Track with GPS*) pauses the
  timer too.
- **Each segment** is logged with its time, the distance GPS measured and its climb (`elev`); the last
  one also carries the outing's **splits** per km or mile (the lifter's unit). Every value stays
  editable as before.
- **History** shows the route (an own polyline on a plain background: no map, no tiles, no key, no
  network) and the splits. On another device, or after the routes were deleted, the splits still show
  from the sets.
- **Profile → GPS routes**: how many routes the phone keeps, *Delete all routes*, and *Include routes
  in backups* (off by default).

## Accuracy, interval and battery

Chosen in `GeolocatorSource`:

| Setting | Value | Why |
|---|---|---|
| Accuracy | `best` (satellites) | Coarser modes use Wi-Fi and cell towers, tens of metres off: no use for a pace. `bestForNavigation` adds the car-navigation sensor fusion and costs more for nothing on foot or a bike. |
| Distance filter | none | Fixes keep coming while standing still; that is how auto-pause sees a stop. The app's own filter drops the jitter. |
| Interval | Android 2 s; iOS the system's rate (about 1 s) | The satellite receiver stays on at any interval under about 5 s, so a shorter one costs little; a longer one rounds the corners. |
| iOS activity type | `fitness`, no automatic pausing by the system | iOS would stop updates at a red light and resume late; the app pauses by itself. |
| Background | iOS background location mode with the blue indicator; Android foreground service of type location with an ongoing notification | Started from the screen, both continue with the screen locked on a while-in-use grant. |

The receiver runs only between *Start* and the last segment (or *Log by hand*, or the workout being
finished or deleted: a 30-second check stops a forgotten recording). Expect roughly what any running
app costs: GPS at full accuracy is the main draw. Not measured on a device (see below).

## How the numbers are made (`app/lib/domain/cardio/gps/`, pure Dart, unit-tested)

- **Bad fixes** (`judgeFix`): accuracy worse than 25 m, or a jump needing more than the modality's top
  speed (run 12 m/s, walk/hike 4, ride 25) after allowing both fixes' error circles. Three impossible
  jumps in a row are believed (the old fix was the bad one) and start a new section without distance.
- **Smoothing** (`PositionSmoother`): a one-state Kalman filter per fix, process noise from the
  receiver's own speed (at least 0.5 m/s), else the modality's. A point is added only after 3 m.
- **Lost signal** (no fix for 10 s): the route gets a gap, never a line through the buildings. If the
  lifter moved at a plausible speed meanwhile, the straight distance is counted (a lower bound, nearer
  the truth than nothing) and the time is moving time; if they stood, it is a pause.
- **Auto-pause**: speed over the last 5 s below the stop speed (walk/hike 0.3 m/s, run 0.4, ride 1),
  or no fix for 8 s; backdated to the last movement; resumes above a higher speed so it does not
  flicker.
- **Climb** (`ElevationGain`): altitudes with a vertical accuracy worse than 20 m are ignored, the
  rest eased (running mean for the first few, then exponential) and counted with a 3 m dead band. Ten
  minutes of noisy flat ground stays under 5 m; a climb loses up to about 3 m at its top.
- **Splits** (`routeSplits`): time at each km or mile mark read between the two points around it; the
  last split partial when at least a tenth of a unit.
- Tests use synthetic fixtures (`test/domain/cardio/gps/gps_fixtures.dart`): made-up legs at a
  made-up spot with seeded noise. No real person's route.

## Where the route lives, and why

- **On the phone only**, like progress photos: table `cardio_routes` (schema 20), one row per workout
  and exercise, no sync trigger, deleted with its workout. A route is where someone lives and runs every
  morning: the server does not need it for anything the API or MCP offer, and not holding it means it
  cannot leak from there.
- **Compressed** (`RouteCodec`): delta-encoded zig-zag varints, about 10 bytes a point (lat/lon to
  1e-6°, distance, moving time and altitude to a tenth, time to 0.1 s): some 35 KB for an hour.
- **The summary is synced** on the sets: distance (`meters`), time (`seconds`), climb (`cardio.elev`),
  splits (`cardio.splits`, `cardio.splitM`). The API accepts them (`CardioDetails` in
  `api/src/model/rows.ts`); a `route` key would be stripped.
- **Backups** leave routes out unless *Include routes in backups* is on (then base64 `RouteCodec` bytes
  under `routes`). There is no CSV export of the app's own data.
- **Apple Health / Health Connect**: health 14 writes a route with its workout cleanly
  (`startWorkoutRoute` → `insertWorkoutRouteData` → `finishWorkoutRoute` with the workout's UUID), so a
  workout with a route goes with it when the Health integration is on. Both stores ask for routes as a
  type of their own (iOS "Workout Routes", Health Connect "Exercise routes"), so the lifter decides
  there. A lifter who turned Health on before this version has no route permission until they turn it
  off and on; the workout is still written, without the route.

## iOS (`app/ios/Runner/Info.plist`)

- `NSLocationWhenInUseUsageDescription`: what GPS is for, that it is read only while a session records,
  that the route is not sent to our server and can be saved to Apple Health.
- `NSLocationAlwaysAndWhenInUseUsageDescription`: the app never asks for "Always"; present because the
  location plugin links the API and App Store Connect warns about a missing string.
- `UIBackgroundModes` = `location` (the capability "Background Modes → Location updates"). With it and
  `allowsBackgroundLocationUpdates`, a session started on screen continues with the screen locked on a
  while-in-use grant, with the blue indicator.
- `NSHealthUpdateUsageDescription` now mentions the route.

## Store review

- **App Store**: the `location` background mode is reviewed (guideline 2.5.4: only for features that
  need it). In the review notes say, for example: "Background location is used only while the user records an
  outdoor run, walk, ride or hike they chose to track with GPS, so distance and the route keep counting
  with the screen locked. The app never requests Always authorization." Add a short demo video if asked.
  Privacy nutrition label: *Precise Location*, used for *App Functionality*, **not linked** to the user
  and not collected (the route stays on the device; only distance/time/splits sync). If routes in
  backups are on, the backup is a file the user shares themselves.
- **Google Play**: no `ACCESS_BACKGROUND_LOCATION`, so no background-location declaration form. The
  app declares a foreground service of type `location` (`FOREGROUND_SERVICE_LOCATION`): the Play Console
  asks for a **foreground service declaration** with the use case ("user-initiated workout tracking")
  and a short video of starting a GPS session and the notification. Data safety form: *Precise
  location*, collected? **No** if "collected" means sent off the device (it is not); processed on device
  for app functionality. Health Connect: add *Exercise routes* to the Health Connect permissions
  declaration.

## Not verified here

Real-device GPS quality, background recording over a long run with the screen locked (iOS and
Android), battery use, the Android notification, writing a route to Apple Health / Health Connect on a
device. The simulator run replays a route (`xcrun simctl location … start`).
