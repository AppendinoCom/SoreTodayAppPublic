# Watch protocol, version 1

How the iPhone app and the Apple Watch app talk. The phone's database is the
only source of truth: the phone sends the watch what to show, the watch sends
back append-only events, and the phone applies them through the same workout
controller as a set ticked on the phone. The watch never computes tips or
progression.

Code:

- Dart: `app/lib/domain/watch/` (shapes, view builder, event → command),
  `app/lib/data/watch/watch_channel.dart` (platform channel),
  `app/lib/features/workout/watch/` (providers and the link).
- Phone Swift: `app/ios/Runner/Watch/` (WatchConnectivity and the event queue).
- Watch Swift: `app/ios/WatchCore/` (decoding, events, the workout flow; unit
  tested with `swift test`) and `app/ios/SoreTodayWatch/` (SwiftUI, Health).

## Transport

While a workout runs on the watch, its `HKWorkoutSession` is mirrored to the
phone (`startMirroringToCompanionDevice`, watchOS 10 / iOS 17). The mirrored
session is the live channel both ways: each message is one JSON object,
`{"state": "<json>"}` or `{"event": "<json>"}`, sent with
`sendToRemoteWorkoutSession(data:)`. The phone registers
`workoutSessionMirroringStartHandler` at launch, so a mirrored session also
wakes it in the background.

WatchConnectivity carries everything else, and is the fallback while the
mirrored session is down (no Health session, out of range, iOS 15–16):

| Direction | Call | Key |
| --- | --- | --- |
| phone → watch | `updateApplicationContext` (always) and `sendMessage` (when reachable) | `state` |
| watch → phone | mirrored session when up, and always `sendMessage` when reachable, else `transferUserInfo` | `event` |
| watch → phone | mirrored session; else `sendMessage` when reachable; never queued | `live`, `heart` |
| phone → watch | mirrored session; else `sendMessage` when reachable | `control` |
| phone → watch | mirrored session; else `sendMessage` when reachable | `strap` |

The phone sends each state over both (the context keeps the latest for a
watch that wakes later). The watch sends each event in order over
WatchConnectivity, and first over the mirrored session too when it is up
(`EventDelivery`). The mirror is faster and wakes the phone app, but it is
best effort: data sent while the phone holds no copy of the session (its app
was ended and started again, the copy disconnected) is lost, and
`sendToRemoteWorkoutSession` still reports success. Until 2026-12 the watch
sent over WatchConnectivity only when the mirror call failed, so sets done on
the watch could be lost on the way. The phone drops the second copy by the
event id.

Each value is a JSON string. The phone sends a new state whenever what the
watch shows changes (time stamps aside). On the phone every incoming event is
first appended to `Application Support/watch_events.json`, then Flutter is told
(`eventsAvailable`); Flutter takes them with `takeEvents`. So events that come
while the Flutter engine is not running wait in the file and are applied at the
next start. The queue drops an event id it has seen (last 500 ids, kept in
`watch_events.ids.json`, so a second copy that comes after the app started
again is dropped too). Flutter takes the queue at start, on each
`eventsAvailable` and each time the app comes back to the foreground (an
`eventsAvailable` sent while the engine could not take it is not lost).

Method channel `soretoday/watch`:

| Method | Direction | Argument / result |
| --- | --- | --- |
| `sendState` | Flutter → native | state JSON string |
| `takeEvents` | Flutter → native | list of event JSON strings, removed from the queue |
| `startWatchApp` | Flutter → native | wakes the watch app (`HKHealthStore.startWatchApp`) |
| `eventsAvailable` | native → Flutter | no argument |
| `live` | native → Flutter | live JSON string (below) |
| `heart` | native → Flutter | heart JSON string (below) |
| `sendControl` | Flutter → native | `nextSegment`, `pause`, `resume` or `end` (no longer used by the app's own screens) |

## Versions

Every message carries `"v": 1`. A reader drops a message with another `v`, an
unknown `kind` or a missing required field. Adding an optional field does not
change the version; changing or removing one does.

## What is connected (phone only)

The phone's native layer tells Dart what it knows of the watch link, for the
live workout's Devices indicator and sheet (`lib/domain/devices/`). Nothing
goes over the wire for it; it is read from WatchConnectivity and the
mirrored session on the phone:

- `linkStatus` (Dart → native, returns JSON) and `linkChanged` (native → Dart,
  pushed when a flag changes, and when something arrives from the watch after
  more than 20 s of quiet):
  `{"supported", "activated", "paired", "installed", "reachable", "mirrored",
  "heardAt"}`. `installed` is `WCSession.isWatchAppInstalled`, `reachable`
  `WCSession.isReachable`, `mirrored` a live mirrored workout session (iOS 17+),
  `heardAt` the last event, live reading or hello from the watch.
- The watch reads as **live** while `mirrored` or `reachable`; **not
  responding** when it was heard during this workout and is neither now; **not
  open** when the app is on it and it was not heard during this workout. No
  watch paired, or the app not on it: no indicator at all.
- There is no acknowledgement of a state (`updateApplicationContext` gives
  none) and no measurement of link quality, so the sheet shows neither.
- A Bluetooth strap paired to the phone (`strapProvider`) is shown from its own
  connection and how fresh its last beat is (10 s).

## Phone → watch: state

```json
{
  "v": 1,
  "type": "state",
  "sentAt": "2026-12-08T19:10:00.000Z",
  "rev": 1796757000000,
  "workout": null,
  "finishedId": "01a25715-…",
  "today": { "name": "Day 3: Lower", "exerciseCount": 5, "week": 1 },
  "language": "de"
}
```

`workout` is the open workout (started in the last 12 hours, not finished), or
`null`. `today` is the next program day, shown on the start screen; `null`
without a program. `finishedId` is the workout finished last in those 12
hours, or `null`. `rev` numbers the state (below). `language` is the language
the phone app is shown in (its ISO 639-1 code): the watch, its widgets and the
lock screen keep it and show their own texts in it (`Words`). Added within
version 1: an older phone sends none, and the watch goes by its own system
language.

The state is always the whole picture. `workout` is always written, `null`
when no workout is open; it is never left out to mean "no change".

## Reconciling

The phone is the source of truth, and the watch follows it:

1. **The phone always publishes the full current state.** The state is built
   from the database, not from the screen, so every way a workout stops being
   open sends `workout: null`: finished, thrown away (Discard), deleted from
   history, data wiped, or a phone that starts again with nothing open.
   Moving off the workout screen (to Today, Workouts…) changes nothing: the
   workout is still open, and the watch keeps it. Reset keeps the workout
   open too, started over: nothing logged, `current` back at the start.
   Signing out keeps the data, so it keeps an open workout open. A workout
   started later wins over an older open one.
2. **It goes over the latest-wins channel.** Every state goes into the
   application context, so a watch that is asleep, out of reach or not
   running gets the newest one when it wakes; a message and the mirrored
   session only make it faster.
3. **States are numbered.** `rev` grows with every state: the milliseconds of
   the phone's clock, at least one more than the state before, so it keeps
   growing after the app restarts. The watch takes a state only when its
   `rev` is above the last one it took, so a late copy of an older state
   (the same state comes over up to three channels, in any order) cannot
   bring back a workout the phone has ended. A `rev` more than 10 minutes
   below the last one is a phone clock set back, and is taken. A state
   without `rev` is taken.
4. **The watch reconciles on every state, at launch, when the app comes to
   the front and when the phone comes into reach** (the last two apply the
   application context again):
   - same workout (`id`, or one of `aliases`): follow it. When the phone has
     no set logged any more where it had some (Reset), the watch starts the
     workout over at the phone's `current`;
   - another workout: open it; the watch's own ends: kept in Health when
     sets were logged in it, else dropped, without a summary;
   - a workout new to the watch is taken up at once while it is fresh:
     within 5 minutes of its `startedAt` by the watch's clock
     (`WorkoutView.goesToWatch`, the phone's `WatchWorkout.goesToWatch`),
     so Start on the iPhone puts the watch on the first set with nothing
     logged (W16). Later it is taken up once something was done in it (a
     set logged, an exercise skipped or completed: `hasWork`), at once when
     it opens on cardio, or when the watch asked for it (Start on the
     watch). An old untouched one leaves the watch on Start, which shows it
     as open on the iPhone with "Follow on watch" (`waitingWorkout(at:)`),
     and starts no Health session for it. The phone calls `startWatchApp`
     once per workout: when it first sees it within those 5 minutes, or,
     for one first seen old and untouched (the phone app started again
     mid-workout), with its first set; one first seen old with work done
     leaves the watch alone (`WatchAppOpener`). The phone's Live Activity
     keeps its own rule (`hasWork`). No field of the state carries this:
     both sides apply the same rule to `startedAt` and the exercises;
   - `workout: null` and the watch's workout is `finishedId`: finished on
     the phone; the summary shows, Health keeps it;
   - `workout: null` otherwise: the phone threw it away; the watch drops its
     Health session (nothing is saved), stops any cardio session and goes
     back to Start.
   A workout the watch started alone (W15) is left alone until the phone has
   it. The complications show what the watch app shows, so they follow.
5. **A message from the watch wakes the phone app.** Even after the lifter
   swiped the phone app away, a WatchConnectivity message launches it in the
   background. The watch sends `{"hello": "1"}` when it comes to the front
   with a workout or a Health session, again while a workout is quiet
   (below), and every 30 s while a workout is open and the iPhone is in
   reach. The phone answers with its latest state, if it has one, and
   publishes a fresh one once Flutter is up. A `hello` that comes back
   with an error (the app does not answer, e.g. force-quit and not
   relaunched) shows "iPhone not connected" on the watch until the phone
   says anything again; sets keep being queued meanwhile.
6. **On the phone, the lock screen's Live Activity** ends with a state
   without a workout, and a late live reading of an ended workout does not
   bring it back.

### workout

```json
{
  "id": "01a25715-…",
  "name": "Day 3: Lower",
  "week": 1,
  "startedAt": "2026-12-08T19:15:00.000Z",
  "finished": false,
  "unit": "kg",
  "perKg": 1,
  "current": { "exerciseKey": "d3.leg-extension/leg-extension", "setType": "working", "index": 0 },
  "exercises": [
    {
      "key": "d3.leg-extension/leg-extension",
      "name": "Leg Extension",
      "skipped": false,
      "crownWeights": [22.5, 25, 27.5, 30, 32.5, 35, 37.5, 40],
      "start": "last",
      "sets": [
        {
          "type": "warmup",
          "index": 0,
          "kind": "weight",
          "suggested": { "weight": 20, "reps": 8 },
          "last": null,
          "logged": null,
          "repsMin": 8,
          "repsMax": 10,
          "rest": 60
        },
        {
          "type": "working",
          "index": 0,
          "kind": "weight",
          "suggested": { "weight": 35, "reps": 10 },
          "last": { "weight": 32.5, "reps": 10 },
          "logged": null,
          "repsMin": 8,
          "repsMax": 10,
          "rir": 1,
          "rest": 120
        }
      ]
    }
  ]
}
```

- Weights are always in kilograms. The watch shows `weight × perKg` with
  `unit` (`kg` or `lb`).
- `crownWeights` are the weight wheel's weights on the finish step (W3·f), in
  kilograms, lightest first. The phone walks the same `WeightGrid` its tips
  round to (`sheetGrid` → `wheelWeights`): the gym's dumbbells, kettlebells
  (pairs where a bell goes in each hand) and stack, what the plates make on a
  bar or plate-loaded machine, the weight step the lifter picked, kg or lb.
  So with whole kilos on a bar and 1.25 kg plates the list has 35, 37.5, 40
  like the tips, never 37 or 38. Every weight a set of the exercise starts
  from (suggested, last, logged) is in the list as it is; the list reaches
  12 grid weights past the lightest and the heaviest of them and holds at
  most 80 (the ones nearest a starting weight are kept). `0` (no added
  weight, shown "BW") is in it only for a bodyweight exercise; a bodyweight
  exercise with no weight in any set sends `[]`. `[]` means no weight wheel.
  The watch does no weight maths: it shows these and sends one back. Before
  this the list ignored the plates when a step was picked and always held 0;
  an older watch steps through the new list with the Crown just the same.
- `start` (optional) is what the sets of the exercise start from where the
  lifter picked it: `"suggested"` or `"last"` (see `startChosen`). Absent:
  nothing picked, and the watch starts from `suggested`, or from `last` when
  there is no suggestion. The watch takes `start` only when it changed from
  the state before, so a late state cannot undo a pick just made on the
  watch. Added within version 1: an older watch ignores it.
- `current` is the exercise in focus and its next open set (warm-up or
  working): the exercise whose card is open on the phone's workout screen.
  With no card open, or a card opened only to look at a finished exercise,
  it stays on the exercise in focus before; knowing none (the app started
  again), it is the exercise with sets left that was logged in last, else the
  plan's first open one. One rule on the phone (`focusSheetKey`) decides both
  the open card and `current`. When the exercise in focus is finished or
  skipped, the phone opens the next one with sets left in plan order,
  wrapping to earlier ones (done 1, then 3: back to 2), and `current` follows.
  Before this, `current` was always the first open set of the plan's first
  open exercise; the field's shape is unchanged.
- The watch follows `current` when its exercise **changes** from the state
  before: it goes to that exercise's next open set. While the phone's focus
  stays on one exercise the watch moves on by itself (Done, rests,
  supersets), so a state that has not yet heard of a set done on the watch
  cannot pull it back. A rest on screen keeps running (it belongs to the set
  just done); what comes after it becomes the newly opened exercise, which
  starts with Start (W8) when the rest ends. A timed set that runs is not
  interrupted. A watch that was out of reach compares with the last state it
  took, so a focus changed meanwhile is followed on reconnect.
- `type` is the set type (`warmup`, `working`, `drop`, …). `index` is the set's
  position among sets of its type in that exercise.
- `kind`: `weight` (weight × reps: a reps wheel and, where `crownWeights` is
  not empty, a weight wheel), `choice` (a load from a list such as band
  colours: a reps wheel and a wheel of `choices` labels, no kilograms),
  `text` (a weight written as text without a list: a reps wheel only, change
  the load on the phone), `time` (a hold: Start counts up, Done logs
  `seconds`, no wheels), `distance` (Done only), `other` (Done only).
- `completed` (optional, `true` only) marks an exercise completed early on the
  phone or the watch: its logged sets stay, its open sets are not done. The
  watch passes over its open sets as over a skipped exercise's, moves on when
  the set on screen belongs to it, and shows it as done in the overview (not
  struck through). Added within version 1; an older watch ignores it.
- `superset` (optional) is the plan's superset group (`A`, `B`…): members
  alternate set by set after their warm-ups; the watch tags them `A1`, `A2`.
- `note` (optional) is the plan's note, shown read-only in the set menu and
  on the detail page.
- `ownNote` (optional) is the lifter's own note the phone's card shows for
  the exercise (the newest, `OwnNoteLine`), shown read-only on the detail
  page. Added within version 1: an older watch ignores it.
- `plan` (optional) is the plan's working sets at a glance for the detail
  page: `{ "sets": 3, "repsMin": 8, "repsMax": 10, "rir": 2 }`, shown
  `3 × 8–10 · RIR 2`. Warm-ups never count. `repsMin`/`repsMax` only when
  every working set asks for the same reps, `repsText` for a count named in
  words (`AMRAP`), `seconds` for sets by time; `rir` is the lowest RIR the
  plan sets on a working set and `rirMax` the highest where they differ
  (`RIR 0–1`); no RIR where the plan sets none. Absent without a plan.
  Added within version 1: an older watch ignores it.
- `choices` (optional) is the load list, easier to harder:
  `[{ "label": "Green", "color": "#2E7D5B" }]`; `color` is optional.
- `substitutes` (optional, only for an exercise of a plan slot that is not done)
  are what "Change exercise" offers, best first, at most five:
  `[{ "id": "hammer-curl", "name": "Hammer Curl", "reason": "Same muscle" }]`.
- `suggested`, `last` and `logged` are set values (below). `suggested` is
  today's suggestion: the tip's weight and reps, else the weight a set
  extension carries, else the row's reference (`setStartOf`, the rule the
  phone's rows use too). `last` is what this set was last time. The set
  screen shows both, labelled and coloured apart (Suggested teal, Last time
  blue); one tap picks which the set starts from, and equal values show as
  one line. The rest screen shows the next set from it too (W5), so the watch
  needs no separate "next set" field and computes no weight of its own; an
  older phone's state works unchanged.
- `entered` (optional) is what the lifter typed into the phone's row of this
  set and has not ticked: only the fields typed (a weight in kilograms or a
  load by name, reps, seconds, RIR), absent while nothing is typed and once
  the set is logged. The phone sends it once typing pauses (0.7 s) or the
  field is left, so a half-typed "2" of "22" never reaches the watch; values
  typed for another set ride on that set only. The watch starts the set from
  it: each typed field replaces the same field of what the set would start
  from (the pick, `start`, fills the rest), so a typed value wins over a pick
  for its set only. The set screen shows it as the one big target labelled
  "Entered on phone"; where Suggested or Last time would start the set
  elsewhere, a tap on that label sets it aside on the watch (nothing is sent)
  and shows them as usual, with "Use what's on phone" to go back; typed again
  on the phone, the new value counts. Done logs it (the finish step's wheels
  start from it, and an entered weight is in `crownWeights` as it is).
  Cleared on the phone, the set starts from `suggested` / `last` again.
  Added within version 1: an older watch ignores it, an older phone never
  sends it.
- `rir` is present only where the plan asks for RIR, never on warm-ups.
- `rest` is the rest in seconds after the set; absent when the timer is off.
- `restEndsAt` (optional, on the workout) is when the rest running on the
  phone ends; absent while none runs. See "The rest" below.
- `pausedSeconds` and `pausedAt` (optional, on the workout) are the seconds of
  the workout's pauses that ended and the start of the pause going on
  (docs/adr/0006-workout-pause.md); absent when there were none and while
  none runs. The watch's clock is the time from `startedAt` without them and
  stands still with "Paused" while `pausedAt` is set. Added within version 1:
  an older watch counts the pauses in, an older phone never sends them.
- `stats` (on the workout) is the workout so far for the stats page:
  `{ "volumeKg": 520, "setsDone": 1, "setsTotal": 10 }`. Working sets only,
  never warm-ups: `volumeKg` is kilograms × reps of the sets logged,
  `setsTotal` the sets logged plus the sets still open in exercises not
  skipped or completed (`watchStatsOf`). The watch adds the sets it logged
  that the phone's state does not hold yet, and shows a figure only where it
  has data (no volume before a weight). An older phone sends none and the
  watch counts its own view the same way; an older watch ignores it. Heart
  rate and elapsed time are the watch's own: the phone never sends health
  data.
- Optional fields are left out when empty.

### The rest

The phone sends every rest it runs, however it began: a set logged on the
phone or the watch, or the Rest button pressed at any moment. `restEndsAt`
(milliseconds, UTC) is in each state while that rest runs and moves with
it (+15 s / −15 s on the phone); it is gone once the rest is skipped, runs
out or the next set starts another. Added within version 1: an older watch
ignores it, an older phone never sends it.

The watch (`WorkoutFlow.followPhoneRest`):

- shows a rest new to it at once over the set or the next exercise's Start
  (the rest screen with the set it leads to), and goes back there when it
  ends; no "did you do more?" chips, as nothing was logged on the watch;
- takes the phone's end for the rest on screen, also for the rest after
  Done on the watch once the phone has started it too (the two are one
  rest from then on);
- ends the rest shown for the phone's rest when the phone's is gone
  (skipped there, or the next set logged there);
- never takes the same rest twice: after Skip on the watch a state sent
  before the phone heard of it does not bring the rest back;
- shows no rest over a timed set or the summary.

At every rest's end the watch plays a strong double haptic
(`.notification` twice), and a tap 10 s before (`RestCue`); a rest that
the phone reports over up to 3 s before the watch's own timer counts as run
out, one stopped earlier as skipped (no haptic). Skip and the Crown on the
watch send `restChanged` (below), so the phone's timer, its end
notification and the Live Activity follow.

### cardio

The workout carries the lifter's heart-rate zones when they are known:
`"zones": [118, 137, 155, 172]` (the lower bounds of zones 2–5) and
`"zoneAlerts": false` when the alerts are off. `"phaseHaptics": false`
when a change of phase should not play its pattern on the wrist,
`"phaseCues": false` when it should not show its full-screen card, and
`"heartPrimary": "watch"` when the watch's own sensor comes before a strap
the phone forwards (the strap then stands in while the sensor is silent;
absent: a fresh strap comes first).

A cardio exercise carries `cardio`:

```json
{ "modality": "outdoorRun", "activity": "running", "location": "outdoor", "poolLength": 25, "asksEffort": false }
```

- `activity` is the Health activity: `running`, `walking`, `cycling`, `hiit`,
  `rowing`, `elliptical`, `stairs`, `mixedCardio`, `swimming`, `hiking` or
  `other`.
- `location` is `indoor`, `outdoor`, or `ask` (walks and swims: the watch asks
  and remembers the last answer; a swim answers `pool` or `openWater`).
- `asksEffort` is `false` when the watch should not ask "How did it feel"
  (runs judged by pace).
- `clock` (optional) is the session's clock once it was started on the phone
  or the watch; absent before. Added within version 1.

#### One session clock

The phone and the watch run one cardio session on one clock, kept by the
phone (`SegmentClock`, stored on the phone under the device-only setting
`cardioClocks`, so it survives the app being ended) and sent in every state:

```json
"clock": {
  "startedAt": "2026-12-09T17:01:00.000Z", "pausedAt": "2026-12-09T17:20:00.000Z",
  "paused": 45, "index": 1, "segments": 6, "segmentStart": 600,
  "done": [600], "changedAt": "2026-12-09T17:20:00.000Z"
}
```

- `startedAt` is when the session started, on whichever device it was started.
- `paused` is the seconds spent paused before `pausedAt`; `pausedAt` is set
  while paused. The session's time at any moment is
  `(pausedAt ?? now) − startedAt − paused`, on both devices.
- `index` is the segment on of the phone's `segments` (the exercise's planned
  sets, extras left out), begun `segmentStart` running seconds in; `done`
  the seconds each finished segment took. `index == segments` means the
  session ended.
- `changedAt` is the last start, pause, resume, next or end on either device,
  or a restart of the segment on the phone.
- **Restart phase** (phone only, with Undo) keeps `index` and moves
  `segmentStart` to the running seconds of that moment; Undo puts the old
  value back. The session's own time runs on.

The watch:

- **starts** its session (and its Health session) on its own when a state
  carries a clock that is running, not ended, for the cardio exercise it is
  on and no session runs yet, with no tap: Start on the phone starts both.
  The same rule takes a session up again after the watch app was relaunched.
- **follows** the clock while its session runs: its start and pauses become
  the session's (so both show one time), a pause or resume pauses or resumes
  the Health session, a segment the phone moved on to is moved on to (never
  back), a later `segmentStart` of the segment it is on starts that segment
  over (its distance, heart rate and zone time too; the earlier value brings
  them back), and an ended clock ends the session: the watch logs its segments
  with heart rate and zone time, without asking "How did it feel". A clock
  whose `changedAt` is more than a second older than the watch's own last
  change is left alone (it crossed the watch's own change on the way).
- counts its segments from the end: when it joined after some segments were
  done, its first segment is the phone's `segments − its count`.

Everything the lifter does to the session on the watch goes to the phone as
a `cardioControl` event (below); the phone's clock does the same at the
event's `at`, and the next state carries it back.

When the phone finishes the workout while the watch's session still runs, the
watch ends and logs the session first, then shows the summary.

When the watch logs a segment the phone logged already (its timer ended it,
GPS measured it), the phone keeps what the watch did not measure (the
distance and details such as incline, climb and splits) and adds the watch's
heart rate, zone time and effort.

Each of its sets is a segment and may carry
`"segment": { "kind": "work", "zone": 2, "pace": [300, 330] }`: `kind` is
`warmup`, `work`, `recovery` or `cooldown`, `zone` the target zone, `pace` the
target range in seconds per km. A set's `suggested.seconds` or
`suggested.meters` is the segment's length.

A session the lifter started on an activity of their choice has one set whose
segment carries `"goal": "none" | "time" | "distance"` (and no `zone`). Its
`suggested.seconds` or `suggested.meters` is then a goal, not an end: the
segment never ends by itself; when the goal is reached the watch plays a
success haptic and shows "Goal reached" once, then shows the time so far until
the lifter ends the session. With `"none"` it has neither.

A guided session (Fat burn, Endurance, Tempo or Intervals) carries
`"guide": "fatBurn" | "endurance" | "tempo" | "intervals"` on every segment,
and `"zoneTo"` when the segment's target spans more than one zone:
`{ "kind": "steady", "zone": 2, "zoneTo": 3, "guide": "endurance" }` means
stay in zones 2 to 3. `zone` stays the low end, so a watch that does not know
`zoneTo` still reads a target zone. With `guide` the watch shows the current
segment, the time left and the range in bpm from `zones` (a zone's top is the
next zone's lower bound less one: `118–135 bpm`, `Up to 135 bpm`,
`154 bpm and up`), or the talk test in words without `zones`, and whether the
heart rate is in, below or above it. The out-of-zone alert counts the whole
span as in range and names its near end. Both keys are optional; a watch
ignores keys it does not know.

A part of an interval set carries `"round"` (1-based) and `"rounds"`: the
round it is in, a rest sharing its work's round. The watch's phase card says
`Round 4 of 7` under `WORK 0:30`. Both are optional; a segment outside an
interval set has neither.

The watch runs the segments as one Health part of its own (a workout of
strength, a run, then strength is saved as three Health workouts, tagged with
`HKMetadataKeyExternalUUID` = `id`, `id:2`, `id:3`) and logs one set per
segment with `setLogged`.

### set values

`{ "weight": 35, "weightText": "red band", "reps": 10, "seconds": 45, "meters": 400, "rir": 1, "hr": 142, "hrMax": 171, "zones": [0, 600, 240, 30, 0], "effort": 6 }`
— every field optional. `hr` is the average heart rate, `hrMax` the highest,
`zones` the seconds in zones 1–5, `effort` "How did it feel" 1–10 (on a
session's last segment).

### No phone in reach (W15)

With no workout open the state also carries `preview`: today's program day
laid out whole as it would start now (sets, tips, substitutes), with `id`
empty and `day` naming the program day. The watch keeps the last state that
had one on disk. Start with the phone out of reach starts from it under a
new lowercase UUID and sends `workoutStarted` first; every event then waits
in `transferUserInfo` until the phone is near. Until a state names that id
(or lists it in `aliases`, after a merge) the watch keeps its own workout
and leaves the phone's states alone. A workout merged into the phone's one
carries `"aliases": ["<watch id>"]`, and the watch then follows the phone's
workout.

## A workout gone quiet

A running `HKWorkoutSession` keeps the watch app in front on every wrist
raise. When the phone app is dead (swiped away) its database still has the
workout open, so no state ends it. The watch never ends a workout by itself,
because that could lose a real session. Instead it asks, and it always has a
way out that works with the phone away:

- **Swipe right during a workout:** *End workout* opens the summary, and
  *Save* keeps it in Health and sends `workoutFinished` (queued with
  `transferUserInfo` while the phone is away). *Stop on watch* ends the
  Health session without saving anything and goes back to Start. It sends
  nothing: the phone keeps its workout, and Start then reads *Follow on
  watch* to take it up again. The watch remembers the last 20 workouts it
  stopped, so a later state does not open them again.
- **"Still going?"** shows (with a haptic) when the watch holds a workout the
  phone started and there was **no new state from the phone and nothing done
  on the watch for 15 minutes** (a set, a Crown turn, a tap). It is checked
  every 30 seconds and on every wrist raise. It offers *Keep going* (asks
  again after another 15 minutes), *End workout* or *Stop on watch*. It is
  never shown during a rest, a timed set or a cardio session, which end by
  themselves, and never for a workout started on the watch with no phone in
  reach (W15): there the lifter means it. Half way (7.5 minutes) the watch
  sends `hello` to wake the phone app.
- **A session recovered after a crash or a restart**
  (`handleActiveWorkoutRecovery`). The watch takes the session back with the
  workout id it stored when the session started. The phone's latest state
  then decides: the same workout still open, and the watch shows it again; that
  workout finished (`finishedId`), and it is saved; otherwise it is
  dropped. With no state within 20 seconds, "Still going?" asks (*End*
  saves the session as it is).

When the phone app is back it applies the queued events (`workoutFinished`
finishes its workout). If the phone's workout is gone, the watch goes back to
Start by the rules above.

## Watch → phone: live

During a cardio session the watch sends a reading every 2 seconds (P1, and the
phone's lock screen P2):

```json
{
  "workoutId": "01a25715-…", "at": "2026-12-08T19:16:20.512Z",
  "exerciseKey": "d3.run/outdoor-run", "hr": 142, "zone": 3, "targetZone": 2,
  "source": "Apple Watch", "segment": 2, "segments": 6, "title": "Work",
  "left": 252, "metersLeft": null, "meters": 1200, "pace": 312,
  "elapsed": 600, "paused": false, "estimate": false
}
```

A reading older than 15 seconds is stale and the phone hides it. `estimate`
says distance and pace are the watch's indoor estimate. `avg` (the session's
average heart rate) and `zoneSeconds` (seconds in zones 1–5 so far) are
optional, added within version 1; the phone's live view shows them as
"Average Heart Rate" and "Time In Zone", and counts its own from the heart
rate it sees when they are absent.

## Watch → phone: heart

In every part of a workout, strength included, the watch sends its own
sensor's heart rate under the key `heart`, at most every 2 seconds, the same
way as `live` (mirror, else `sendMessage`; never queued):

```json
{ "workoutId": "01a25715-…", "at": "2026-12-16T09:28:00.000Z", "hr": 104 }
```

It is never a strap's reading (the phone has that itself). The phone's
Devices indicator and sheet show it for the watch and use it when the watch is
the heart-rate source; a reading over 10 seconds old does not count.

## Phone → watch: control and strap

`control` is one of `nextSegment`, `pause`, `resume`, `end`. The watch
applies it to its session and does not echo it back as `cardioControl`. Since
2026-12 the phone's buttons change the session clock instead, which reaches
the watch with the next state (more reliable: a state is never lost, a
control is best effort). `strap` is a heart-rate strap reading the phone forwards,
`{"bpm": 142, "name": "Polar H10"}`; the watch uses it instead of its own
heart rate while it is under 10 seconds old.

## Watch → phone: events

```json
{
  "v": 1,
  "id": "3f0c…",
  "at": "2026-12-08T19:16:20.512Z",
  "kind": "setLogged",
  "workoutId": "01a25715-…",
  "exerciseKey": "d3.leg-extension/leg-extension",
  "setType": "working",
  "index": 0,
  "weight": 35,
  "reps": 10
}
```

`id` is a lowercase UUID made on the watch, `at` the moment on the watch.

| kind | fields | the phone does |
| --- | --- | --- |
| `sessionStarted` | `workoutId` | marks the workout as written to Health by the watch, so the phone's own Health write skips it |
| `setLogged` | `workoutId`, set ref, set values | logs the set; starts the phone's rest unless the event is older than 2 minutes. From the finish step its `weight` is the weight wheel's (one of `crownWeights`, absent for no added weight) and `reps` the reps wheel's; a choice set sends the load wheel's label as `weightText` |
| `setEdited` | same as `setLogged` | changes a logged set. Sent by older watches only (the "did you do more?" chips during the rest, replaced by the finish step); the phone still applies it |
| `startChosen` | `workoutId`, `exerciseKey`, `source` | the lifter picked on the watch what the exercise's sets start from: `source` is `suggested` or `last`. The phone keeps it for the workout (`WorkoutView.starts`), sends it back as the exercise's `start`, and its empty rows of that exercise show and log the same values. Ignored for a finished workout, an unknown exercise or source. Added within version 1: an older phone drops it, and its rows keep their own starting values |
| `setSkipped` | `workoutId`, set ref | nothing is logged |
| `exerciseSkipped` | `workoutId`, `exerciseKey` | marks the exercise skipped |
| `exerciseOpened` | `workoutId`, `exerciseKey` | the lifter picked the exercise in the watch's overview (W9): the phone opens its card, which makes it the exercise in focus (`current`). Ignored for a finished workout and an unknown exercise. Added within version 1: an older phone drops it, and its card stays where it was |
| `exerciseCompleted` | `workoutId`, `exerciseKey` | completes the exercise early at `at`: its logged sets stay, its open sets are not done (not failed); the exercise reads as completed (`"completed": true`) and the flow moves on. Ignored for an exercise that is complete, skipped or completed already |
| `setAdded` | `workoutId`, `exerciseKey`, `setType` | adds one set of that type to the exercise |
| `exerciseSwapped` | `workoutId`, `exerciseKey`, `exerciseId` | swaps the slot's exercise for this workout only; its key changes to `slot/exerciseId`, and the watch follows the slot |
| `workoutFinished` | `workoutId`, `healthSaved` | finishes the workout at `at` |
| `cardioControl` | `workoutId`, `exerciseKey`, `action`, `segment` | the lifter did `action` (`start`, `pause`, `resume`, `next` or `end`) to the cardio session on the watch at `at`; the phone's clock of that session does the same at `at` (a session started on the watch starts the phone's clock at the watch's start). Dropped when the clock changed after `at`, and a `next` when the clock is no longer on `segment` (the phone's number of the segment the watch was on), so Next on both devices moves on once |
| `restChanged` | `workoutId`, `endsAt` (optional) | the lifter changed the rest on the watch at `at`: Skip (no `endsAt`) or the Crown (it now ends at `endsAt`). The phone skips or moves its running rest of that workout by the difference. Ignored without a running rest of that workout, for a rest the phone started more than 5 s after `at` (a newer one), or when older than 2 minutes |
| `workoutDiscarded` | `workoutId` | End → Discard on the watch: the phone throws the workout away as its own Discard does (rest stopped, workout deleted, `workout: null` follows). Ignored for a finished workout (a late Discard never deletes one) and an unknown one |
| `startRequested` | — | opens today's program day (resumes a paused program first); the new workout comes back in the next state |
| `workoutStarted` | `workoutId`, `day` | the watch started today's day alone (W15): the phone makes the workout under `workoutId`, started at `at`, from `day` (`{program, cycle, week, day}`); if another workout is open it holds the workout's events and asks once: **Keep both** (make it) or **Merge** (its events go into the open workout) |

`cardioControl` was added after the first release of version 1 too: an older
phone drops it, and its clock does not follow the watch.

### Finishing a set on the watch (W3·f)

Done on the set screen does not log at once any more for a set with wheels
(`weight`, `choice`, `text`): it opens the finish step with native wheel
pickers, the reps wheel preselected and in focus (the Crown turns it), the
weight (or load) wheel beside it, focused by a tap. OK logs one `setLogged`
with both values and moves on (rest or next set); pressed untouched it logs
what the set started from, so the common case is one press. ✕ goes back to
the set, nothing sent. The finish step is not taken away by the phone's
focus moving or a rest started on the phone; a set logged meanwhile on the
phone ends it. The rest no longer asks "did you do more?": the reps were
answered before the rest, in one place.

### Pages

The watch lays a workout out as pages swiped sideways, as Apple's Workout
app does (docs/WATCH_APP.md, "Pages"): detail · **main** · stats · media.
Nothing about the pages travels; the phone only adds what they show
(`plan`, `ownNote`, `stats`). The watch goes back to the main page when what
it shows moves on (a new set, a rest starting or ending, the focus moved to
another exercise, a cardio segment, a pause) and when the wrist is raised
(`MainMoment` in WatchCore); a turn of a wheel, a pick of Suggested or Last
time, a rest moved by 15 s or the same state again does not move it. Rests
keep running and their haptics play on whichever page is shown.

### The end of a workout on the watch

Finish (`workoutFinished`) and Discard (`workoutDiscarded`) travel like every
event: over the mirror when it is up and always over WatchConnectivity,
queued with `transferUserInfo` while the phone is away, in order. The watch
saves (or drops) its Health workout itself first, so nothing waits for the
phone. On the phone:

- a copy that comes twice is dropped by its id; a finish of a finished
  workout is ignored (one finished on the phone meanwhile keeps the
  phone's time);
- a set that arrives after the finish (its WatchConnectivity copy came
  later than the finish's mirrored one) is still logged into the finished
  workout, dated within it, and starts no rest;
- events of a discarded workout find no workout and are dropped.

`workoutDiscarded` was added after the first release of version 1: an older
phone drops it, and the workout stays open there.

`restChanged` was added after the first release of version 1 too: an older
phone drops it, and its rest runs on after a Skip on the watch.

`exerciseCompleted` was added after the first release of version 1 (append-only):
an older phone does not know the kind and drops it, so the watch's own flow has
moved on while the phone still shows the exercise open.

The phone ignores an event for an unknown workout, sheet or set, a set changed
on the phone after the event's `at`, a finish of a finished workout and a start
while a workout is open.
