# Apple Watch app: screens and behaviour

*The design the watch app was built from, 2026-12-08, with the changes made while building it. The mockups it names (e.g. **W3**) are not part of the public copy. What phone and watch say to each other is in [`watch/protocol.md`](watch/protocol.md).*

The screens below are written in English; the watch speaks the language chosen in the phone app (`language` in [`watch/protocol.md`](watch/protocol.md)).

---

## 1. Principles

1. **Thin client of the phone's workout.** The phone decides what comes next: the plan, the suggested weight (tips, progression rule), the previous values, the rest time, supersets, week changes. The watch shows one step of that and reports what happened. It has no plan editor, no history browser, no settings beyond a few watch-only switches.
2. **The default path through a set is one tap.** Every set arrives pre-filled with the value the phone would log for an untyped tick today: the suggested weight and target reps where the plan or a tip gives them, otherwise last time's values (`SetLine.reference`, `previousValueOf`). **Done** logs exactly that. One tap on the *Last* line swaps to last time's values instead, for a day without a record attempt (W3·l). Nothing is typed on the watch.
3. **One workout, two screens.** A workout started on the iPhone opens on the watch by itself, and one started on the watch shows up on the iPhone. Whatever is logged on either device appears on the other within a second while they are near each other; the iPhone shows the latest state whenever it is opened.
4. **Change only when something differed.** The Digital Crown adjusts the *focused* value; nothing is focused until the lifter taps a value. No mode switches, no keyboards.
5. **One decision per screen.** A screen asks one thing (log this set? how many reps? start which workout?). Secondary actions live one swipe or one long press away, never beside the main button.
6. **Readable at a glance mid-set.** The weight × reps line is the biggest text on screen (at least 30 pt on 41 mm); the main button spans the full width and is at least 52 pt tall, so it works with sweaty fingers, gloves and from the wrist-raise state. Heart rate is always visible but small.
7. **Haptics carry time.** Rest ending, a segment changing, a set auto-advancing: each has its own haptic so the lifter need not look.
8. **Same look as the phone.** Dark watch background (black, as watchOS expects), the phone's teal accent `#3B8C8C` (lighter `#5FB3B3` for text on black), amber `#D4A017` for warm-ups and warnings, pink `#D6337A` for heart rate, green `#2E7D5B` for "done". SF Pro Rounded numbers.
9. **Product rules carry over.** RIR appears only on sets where the plan sets it, never on warm-ups. No social features. Bands and other list loads are shown by name, never as a number.

---

## 2. Screens

Interaction legend: **Tap**, **Crown** (Digital Crown), **Swipe** (left/right between pages, up/down to scroll), **Long press**, **Action** (Action button on Ultra), **Double tap** (finger double-tap gesture on Series 9+/Ultra 2+, maps to the screen's primary button by watchOS rules).

### W1 · Start (no workout running)

Shown when the watch app opens and no workout is in progress on either device.

- **Header:** today's date; the active gym name in small text (it steers the Smart workout).
- **Primary card:** what the phone's Today screen would start: *"Push A · Week 3 Day 2"* with *"6 exercises · ~55 min"* and a big **Start** button. On a rest day of the week plan: *"Rest day"* and the card shows the next planned day, still startable.
- **List below (scroll with Crown):** *Routines* (the lifter's routines, most recently used first), *Smart workout* (generated for the active gym, the phone builds it), *Cardio* (the suggested session for today if any, then modalities: Run, Walk, Ride, Swim, Row, Bike, Elliptical, Stairs, Hike, Other). Whatever starts here also opens on the iPhone (W16 is the reverse).
- **Interactions:** Tap a card → W2 (pre-start). Crown scrolls. Double tap = Start on the primary card. Action button = start the primary card.
- **No phone in reach:** the list comes from the last snapshot the phone sent (see §5); items that need the phone (Smart workout) are dimmed with *"Needs iPhone"*.

### W2 · Pre-start

- Workout name, exercise count, the first exercise, the gym. On a program **intro week** or **deload week** a coloured badge: *"Deload week · lighter loads"* / *"Intro week"*.
- **Start** (big). The workout appears on the iPhone at the same moment; there is no "start on iPhone too" choice because both always show the same workout (§5).
- **Interactions:** Tap Start → workout session begins (HealthKit session starts, 3-2-1 countdown skipped by default) → W3. Swipe right = back to W1.

### W3 · Set screen (the heart of the app)

*Redesigned 2026-12-10 after a real workout: the lifter could not tell last time from the suggestion, could not log a different weight after a set, and a bare reps number gave no hint that it could be changed.*

Top to bottom on 40/41 mm (the screen scrolls when it needs to):

| Row | Content | Example |
|---|---|---|
| Status | elapsed time · heart rate · phone link | `23:41 ♥ 128` |
| Exercise | name, one line | `Incline DB Press` |
| Set | *Set 2 of 4*, warm-ups in amber, superset tag | `Set 2 of 4` |
| **Target** | what the set starts from, largest text | `32.5 kg × 8` |
| Effort | only when the plan sets RIR on this set | `RIR 2` |
| **Suggested** | teal row, sparkle icon, filled and ticked when picked | `SUGGESTED 32.5 × 8` |
| **Last time** | blue row, clock icon, filled and ticked when picked | `LAST TIME 30 × 9` |
| Button | full width **Done** | `Done` |

- The two rows are 44 pt tall full-width buttons: one tap on the other row picks it (W3·l). Default: Suggested when there is one, else Last time. Equal values: one small line *Suggested · same as last*. Only one of them: one small line, not a button.
- **Tap Done / Double tap** → the finish step (W3·f). A set by time (W6) starts and stops instead; a set by distance logs at once.
- **Long press** → W4 set menu. **Swipe right** → the exercise's detail (W9), **swipe left** → stats, then media (see *Pages* below).
- The Crown does nothing on this screen; values change only on the finish step's wheels.

### W3·f · Finish the set (wheels)

- Native watchOS wheel pickers (`Picker` with `.wheel` style), at most two side by side: **REPS** on the left, preselected to the target and in focus (the Crown turns it, haptic detents), **KG/LB** on the right (a tap focuses it; the caption of the wheel in focus turns teal). Each wheel shows its neighbours above and below, so it obviously scrolls; a finger scrolls it too.
- **OK** (full width, double tap) logs both values and moves on (rest or next set). Untouched, OK logs what the set started from: one press in the common case. **✕** (top left) goes back to the set, nothing logged.
- The weight wheel's values come from the phone (`crownWeights`): the grid of the phone's tips (gym dumbbells, kettlebells, stack, the plates on a bar, the picked weight step, kg/lb), around the weights the exercise starts from. The watch does no weight maths.
- A choice exercise (bands, levels) shows a **LOAD** wheel of its labels instead of kilograms. A text load keeps the reps wheel only. A bodyweight exercise without weights has no weight wheel; with added weight the wheel starts at *BW*. A set by time or distance has no wheels.
- The rest after it asks nothing more: the old "did you do more?" chips and *Reps done* picker during the rest are gone, so reps are asked in one place, before the rest, where the weight can be said too.

### W3·l · Last time instead of the suggestion

- One tap on the *Last time* row → the big target becomes last time's values; the row fills blue with a tick. One tap on *Suggested* goes back. A light haptic confirms.
- **Scope:** the pick holds for the remaining sets of **this exercise in this workout**; each set takes last time's value at its own position. The next exercise starts on the suggestion again.
- **The phone follows:** the pick is sent as `startChosen`; the phone's empty rows of that exercise show and log the same starting values, and the phone echoes it back as the exercise's `start`.

### W4 · Set menu (long press on W3)

A short list, one tap each:

- **Skip set** (logs nothing, marks skipped like the phone)
- **Add a set** (one more of the same kind after this one)
- **Change exercise** (W10 swap)
- **Skip exercise**
- **Complete exercise** (only once a set of it is logged: keeps what was logged, the open sets are not done, and moves on; the same as *Complete exercise* in the phone's exercise menu)
- **Effort** (only when the plan sets RIR: pick 0–4+ with the Crown)
- **Notes** (read-only: the exercise note and the plan's note; editing stays on the phone)
- **End workout** (the same as *End workout* on the stats page, swipe left from the workout: opens W11)

### W5 · Rest timer

- **Ring** around the screen counts down the planned rest (`PlannedSet.rest`; superset rest inside a superset). Big remaining time in the centre.
- **Under the time:** nothing to answer: since 2026-12-10 the reps (and weight) are said on the finish step (W3·f) before the rest. The "did you do more?" chips and the *Reps done* picker that were here are gone.
- **Under the ring, after the chips (at once when there are none):** the next set, so the lifter can load it while resting: the exercise (teal *Next: Curl* when it is the next exercise), the target in large type (*32.5 kg × 8*: what Done will log there, i.e. the phone's suggestion for that set, last time when switched to it, today's earlier weight for a set without one), and *Set 2 of 3 · RIR 2* (*Warm-up 2 of 2* in amber; RIR only where the plan sets it, never on a warm-up). After the last set of the workout: *Nothing next · last set done*. The watch computes no weight of its own; it shows the set's `suggested` from the phone's state (`WorkoutFlow.nextSetLine`).
- **Interactions:** **Crown** adds/removes 15 s. **Tap Skip** → W3 of the next set. **Double tap** = Skip. Swipe right → controls.
- **Haptics:** 10 s before the end a light tap, at 0 a strong "start" pattern (same as watchOS interval timers). If the wrist is down the watch lights up (raise not needed; the haptic is the signal).
- **Ends:** at 0 the screen becomes W3 for the next set automatically, with the timer turning into "+0:12 over" in amber so taking longer is visible but not nagging. The actual rest is recorded (`restSecondsActual`) when the next set is logged, as on the phone.

### W6 · List loads and time / distance sets

- **List-mode load (`input: choice`):** the target shows the value's **name** with its colour dot: *"● Green × 12"*. Tapping the load focuses it; the Crown walks the list in order (easier ↔ harder by `laterIs`), never showing numbers. Text loads (free text) show the text and cannot be changed on the watch (*"Change on iPhone"*).
- **Time set** (holds, planks, `time` progression): target *"Plank · 0:45"*. Main button is **Start** → the screen counts up with the target as a ring; at the target a haptic; **Done** stops and logs the actual seconds. Crown before start changes the target.
- **Distance set** (carries, sled): *"Farmer carry · 40 m × 32 kg"*; one tap Done like a weight set.

### W7 · Warm-ups

- Warm-up sets are amber: chip *"Warm-up 1 of 2"*, the tip weight (`warmup_tips`), reps range. **Never an RIR.**
- Rest after a warm-up is the plan's warm-up rest (often 15–45 s); the ring is amber.
- In the long-press menu (§6, item 10): a single **"Warm-ups done"** button that logs all remaining warm-ups as suggested, for lifters who do them but do not want to tap each.

### W8 · Next exercise

Shown after the last set of an exercise (instead of rest, or as the rest screen's content).

- *"Next: Cable Fly"*, *"3 sets · 15 kg × 12"*, the exercise's first set target, a small media thumbnail only if the phone already cached one (no download on the watch).
- **Interactions:** **Tap Start / Double tap** → W3 of its first set. **Long press** → swap (W10) or skip. **Crown** scrolls the remaining exercises; tap one to do it out of order (the phone keeps the order flexible).
- **Supersets:** inside a superset group the next screen is the *partner* exercise immediately (no rest, or the short superset rest), with a teal **A1 / A2** tag on W3 and *"Superset · round 2 of 3"*. Rest comes after the last exercise of the round.

### Pages (since 2026-12-10)

A workout is four pages swiped sideways, as in Apple's Workout app, with page dots; the main page is the default.

| Page | Lifting | Cardio |
|---|---|---|
| ← Detail | W9: the exercise in focus (name, plan line `3 × 8–10 · RIR 2`, the plan's note, the lifter's own note, every set done / current / upcoming / passed with last time under it), then every exercise to jump to | Controls (Pause, Next segment, Lock water, Zone alerts, End) and a guided session's plan |
| **Main** | the set (W3), the finish step (W3·f), the rest (W5), the next exercise (W8), the summary | the heart rate, zones, time in zone, elapsed (W12) |
| Stats → | elapsed, heart rate, volume, sets done of all; then End workout and Stop on watch | segment left, distance, pace, average heart rate, target, time in each zone |
| Media → | Now Playing (system) | Now Playing (system) |

- Only what has data shows on stats (no heart rate without a reading, no volume before a weight).
- **Back to main** whenever what the main page shows moves on: a new set, a rest starting or ending, the focus moved to another exercise (on the phone or by a jump), a new cardio segment, a pause; and on a wrist raise. Turning a wheel, picking Suggested / Last time, moving the rest by 15 s or the same phone state again does not move the page. One rule in WatchCore (`MainMoment`).
- The Crown turns the wheels and the rest on the main page; pages change only by swiping, so the two never fight. A running rest keeps running and its haptics play on any page.
- The phone computes what the detail and stats pages show (`plan`, `ownNote`, `stats` in the state); heart rate is the watch's own session, never sent.

### W9 · Exercise detail and overview (swipe right from W3)

The detail page above. Under the exercise in focus, the compact list of all exercises: a progress ring per exercise (sets done of planned), current one highlighted, skipped ones struck through. Tap one to jump to it; the page goes back to main. Crown scrolls.

### W10 · Swap exercise

The phone's substitutes for the active gym, top 5, with the reason in small text: the plan's own choices, then exercises on *other equipment* (`substitutesElsewhere`, for a machine somebody is on), then the *same muscle* (`rankSubstitutes`). Tap one → it replaces the slot for this workout (history follows the slot, as on the phone). *"More on iPhone"* at the bottom. Needs the phone or a cached list; without either, the item is disabled.

### W11 · Workout summary

- **Big:** duration, total sets, volume (kg), average and max heart rate, active calories.
- **Records:** *"2 PRs: Incline DB Press 32.5 × 8 (e1RM +1.5 kg)"*.
- **Program:** *"Week 3 Day 2 done · Next: Pull A on Thu"*.
- **Buttons:** **Finish workout** (ends the HealthKit session, saves the Health workout on the watch and sends `workoutFinished`), **Resume**, and **Discard** with a confirmation ("Discard this workout?": the Health session is dropped, nothing saved, `workoutDiscarded` sent). Resume and Discard show only for a workout ended on the watch; one finished on the phone just saves.
- **Reached by** *End workout* on the stats page (swipe left from the workout) or in the set menu (W4).
- **Works with the phone app not running or out of reach.** The Health workout is saved on the watch at once; the event waits in the WatchConnectivity queue (`transferUserInfo`) and the phone applies it when its app next runs (docs/watch/protocol.md, "Events"). With the phone reachable it applies at once: the workout finishes there, the watch's state goes to `workout: null` and the Live Activity ends. While the phone does not answer, the summary says so.
- *Stop on watch* (stats page and "Still going?") is not an end: it leaves the phone's workout open and saves nothing to Health.
- The phone shows its own richer summary when it is opened; nothing needs to be done there.

### W12 · Cardio session with segments

For runs, walks, rides, swims, machines, run/walk intervals (`run_walk.dart`, `CardioTarget`, `segment_clock.dart`).

- **Main page:** current segment kind as a coloured band (*Warm-up* amber, *Work* teal, *Recovery* grey, *Cool-down* blue), segment time left (or distance left), and three metrics chosen per modality:
  - Run / walk / hike: pace, distance, heart rate (+ zone number 1–5 coloured).
  - Outdoor ride / bike: speed, distance, heart rate.
  - Rower / ski erg: time per 500 m only if entered by hand; heart rate, elapsed.
  - Swim: lengths, distance, pace per 100 m (from the watch's swim workout), water lock on.
  - Air bike, elliptical, stairs, jump rope, other: heart rate, zone, elapsed.
- **Target:** the segment's effort as a heart-rate zone (*"Zone 4"*) and, where the plan gives it, a pace range (*"5:10–5:25 /km"*). A small arrow says *faster / slower / on target*.
- **Segment change:** a strong haptic and a full-screen card in the phase's colour, *"WORK 0:30"* with *"Round 4 of 7"* under it in an interval set (else *"Run 3:00 · 4 of 6"*). With phase haptics on, the end of a **work** phase is felt until the lifter notices it: the haptic repeats every 1.5 s and the card (*"Turn Crown or tap to stop"*) stays until a turn of the Digital Crown, a tap on the card or Double tap (the card is the screen's main button); after 20 s it gives up by itself. Every other change (warm-up or rest to work, steady to cool-down) plays the haptic once with a 3-second card: the lifter is waiting for it anyway. The session's clock never waits. The `HKWorkoutSession` keeps the app running with the screen off, so the repeats reach a lowered wrist. A press of the Crown always goes to the system and shows the watch face, which no app can prevent; the haptics stop then too, and the session runs on. The Ultra's Action button has no hook of its own here; whether it reaches the card as the main button can only be checked on a real Ultra (logic: `WatchCore/PhaseAlert.swift`). With phase haptics off a 3-second card only. Distance-only segments end when the lifter taps **Next segment** (Double tap / Action).
- **Zones on the main page:** a thin bar of the 5 zone colours under the metrics, the current zone lit and the segment's target zone bracketed. The heart-rate number takes the colour of its zone.
- **Pages** (see *Pages* above): swipe right → controls (Pause, End, Lock water, Next segment, zone alerts) with the session's plan (done, current, upcoming); swipe left → the stats page (segment left, distance, pace, average heart rate, target, time in each zone), then Now Playing.
- **W12·h · Zone page** (the layout lifters know from the Workout app's zone page, drawn in our colours): elapsed time on top; the 5-zone bar, in which the current zone widens into a label *"♥ Zone 2"* with a marker under it at the exact bpm, and the segment's target zone is bracketed; heart rate as the largest number, in its zone's colour; *time in this zone* for the session; average heart rate. Tapping the bar shows the zone's range for a moment (*"133–146 bpm"*).
- **W12·a · Out of the target zone:** after 20 s above or below the segment's target zone, a double haptic and a 2-second card *"Above zone 2 · ease off"* (or *"Below zone 3 · pick it up"*), at most once a minute, never during the first minute of a segment (heart rate lags). Off with a switch on the controls page and in the iPhone's settings. Segments without a target zone never alert.
- **End:** a short "how did it feel" Crown picker 1–10 (*effort*, used by `cardio_effort_scale`) on modalities judged by effort; skipped automatically for runs with pace. Then the cardio summary **W11·c**: time, distance, pace, average heart rate, and time in each zone as five coloured bars with minutes.
- **Machines without a sensor:** distance and level are not known to the watch; the summary offers the phone's values as "add on iPhone", the watch logs time and heart rate only.
- **W12·t · From lifting to cardio in one workout:** when the next exercise is a cardio block (W8 shows *"Next: Run · 20:00"*), **Start** shows a 2-second card *"Strength saved · 48 min"* above *"Outdoor run starting"*, with a strong haptic, then the run's main page. The heart-rate reading continues without a gap; the elapsed time of the whole workout keeps running in the status row. If the lifter goes back to lifting afterwards, the same card says *"Run saved · 3.4 km"* and lifting continues.

### W13 · Always-on display states

When the wrist is down (`isLuminanceReduced`):

- Black background, teal turns to a dim outline, no animations, seconds hidden (updated once a minute by the system), heart rate shown as last value.
- W3 keeps only: exercise name, *Set 2/4*, `32.5 × 8`. The Done button becomes an outline (taps still wake first).
- W5 rest keeps the next set (exercise, target, set and RIR) and hides the chips and Skip; it keeps the remaining time **in minutes and seconds** (*"1:05"*), as a system timer text (`Text(timerInterval:countsDown:)`), which Apple says the system keeps updating in Always On; the strength workout's `HKWorkoutSession` (started when the watch opens the workout) keeps the app on screen and updating at a reduced rate, so the ring may step less smoothly. The end haptic still fires. (Until 2026-12 it showed *"1 min"*, then *"<1 min"*.)
- W12 keeps segment kind, time left (minute precision), heart rate.

### W14 · Complications and Smart Stack widget

- **Corner / circular:** teal app glyph; during a workout the rest time left or *Set 2/4*.
- **Rectangular (Smart Stack, WidgetKit):** no workout: *"Today: Push A · Week 3"* with a start tap. During a workout: exercise, set, rest countdown (`Text(timerInterval:)` so it ticks without updates).
- **Relevance:** the widget asks for promotion in the Smart Stack around the lifter's usual workout time (from the week plan and the workout reminder).

### W15 · No phone in reach

- If the watch has a snapshot of today's workout (sent by the phone when it was last near, see §5), the workout runs fully on the watch; sets queue locally.
- A small grey *iPhone* glyph with a slash appears in the status row, and a line *"iPhone not connected"* under it (set screen) and above the rest ring; nothing else changes. It shows when the iPhone is out of reach **or** its app does not answer: WatchConnectivity calls a phone in range reachable even when its app was force-quit, so the watch asks (`hello`) every 30 s while a workout is open and counts an unanswered question (`PhoneContact`). Any word from the phone app clears it.
- Things that need the phone are dimmed with *"Needs iPhone"*: Smart workout, swaps not in the cached list, starting a routine not in the snapshot.
- When the phone is back, queued sets go over and the phone's tips for the next sets refresh (only for sets not yet started).

### P1 · iPhone during cardio (treadmill, bike, rower)

The lifter leaves the iPhone on the treadmill console. While the watch runs the session, the iPhone's workout screen turns into a large live view, fed by the mirrored session (§5):

- **Zone** as a big coloured pill (*"ZONE 2"*), **heart rate** next to it, the 5-zone bar with the marker, the segment (*"Run · 4:12 left · 3 of 6"*), elapsed time, and distance and pace where the watch measures them (outdoors; indoors the watch's own estimate, marked *est.*).
- The screen stays on while this view is open (no auto-lock) and is readable from about a metre: the zone and the heart rate are at least 64 pt.
- Taps: **Next segment**, **Restart phase** (in the phase card, running or paused, with Undo), **Pause**, **End**; anything else (editing the plan, notes) is one tap away as on today's workout screen.
- **Heart rate comes from the chosen source** (§4, *Heart-rate source*): a small pill at the top names it (*"♥ Polar H10"*, *"♥ Apple Watch"*). With a chest strap paired to the iPhone the whole view works **without any watch**. With no source at all it shows the segment clock only, as the phone does today.

### P2 · iPhone lock screen and Dynamic Island

A Live Activity for the running workout, so the zone and heart rate stay visible when the phone locks:

- **Cardio:** zone pill, heart rate, segment and time left; the Dynamic Island shows *Z2 · 142*.
- **Strength:** exercise and *Set 2/4*; while the app's rest timer runs, the rest counts down (lock screen: *Rest* and the time on the right; Dynamic Island: a timer symbol and the time in compact, the time in minimal, label, time, exercise and set in expanded). The phone sends the rest's end through `soretoday/live_activity` (`lib/features/workout/rest/rest_lock_screen.dart`) whenever it starts, is made longer or shorter, is skipped, runs out or the next set starts a new one; the countdown itself runs on its own (`Text(timerInterval:)`), with no update per second and through a suspended app.
- Updated by the app from the mirrored session at most every few seconds (the system budget for Live Activities); the countdown runs by itself in between.
- A tap opens the app on the workout (`com.techcloud.soretoday://workout/<id>`); a workout gone or finished leaves the app as it opens, and the activity ends with the next state the phone publishes.

#### Live Activity lifetime

A force-killed app runs no code, so nothing can end its activity at that moment. The rules (`ios/Runner/Watch/LiveActivityRules.swift`, tested in `RunnerTests`) bound what is left behind:

| When | What happens |
|---|---|
| A workout is only opened | No activity. It starts with the first set logged, exercise skipped or completed (a workout only opened is thrown away quietly on leaving, see "Leaving a workout" below). |
| Each update | Carries a **stale date**: strength **15 min** after the update (longer than any normal rest), cardio **2 min** (readings come every few seconds). |
| During a rest | The stale date is the rest's end (when that comes before the usual 15 min). iOS draws the activity again then, so even with the app suspended the countdown never stops on 0:00 or runs past it: it gives way to the exercise and *Rest over · Set 3/4* with no timer. A rest changed, skipped or followed by a set reaches the activity at once (not held back by the 3 s gap). |
| Stale (no update by then) | The lock screen and Dynamic Island keep the exercise or segment but say *Not updating · Open the app*, with no countdown, heart rate or zone, so a killed app never looks live. |
| Every state the phone publishes (launch, any change) | Activities of workouts no longer open end at once (`.immediate`), those a killed app left behind included; the one of the open workout is taken over and updated. |
| Back in the foreground | The activity shown gets a fresh stale date. |
| `applicationWillTerminate` (iOS calls it when the app is ended while running, not when it was already suspended) | Every activity ends (`.immediate`) and the pending rest alert is cancelled. |
| Finish or discard | The phone publishes no open workout; the activity ends (`.immediate`). |
| Nothing ever runs again | iOS ends any activity after 8 hours and removes it from the lock screen at most 4 hours later. This is the outer bound; no push token is used, so nothing shorter is possible without a server. |

#### Leaving a workout

The back arrow, the iOS edge swipe or Android's back on an unfinished workout (`lib/domain/workout_sheet/leave_workout.dart`):

- **Only opened** (nothing logged, skipped, swapped, reordered, no plan change, no value typed, no cardio timer started): the workout is thrown away quietly, so nothing is left running for the watch or the lock screen.
- **Work done:** a sheet asks: *Keep workout running* (also a tap outside), *Finish workout* (the normal finish), *Discard workout* (with its confirmation) or *Cancel*.
- A workout kept running shows above the tab bar on every tab (*Workout in progress · Resume*).

### P3 · Heart-rate source (iPhone settings)

Settings → Heart rate. A short grouped list: **Automatic / Apple Watch / Bluetooth strap / None** as one choice, below it the paired strap (*"Polar H10 · Connected · 82 %"*, *Forget*) and **Find a strap**, which scans and lists nearby straps by name with signal strength; tap one to pair. A line under the choice says in plain words what Automatic will use right now (*"Using Polar H10; Apple Watch when the strap is off"*). The zone settings (§4) sit on the same screen. Details in §4, *Heart-rate source*.

### W16 · Started on the iPhone

The lifter taps Start on the iPhone (a program day, a routine, a free or a Smart workout); the watch app opens by itself at once (§5, `startWatchApp`) and goes straight to the workout's first set, with nothing logged yet: the watch is the remote control of the phone, and nothing is started twice. If the watch app is already open (on Start or anywhere outside a workout), it takes the workout up by itself the same way; *Open on iPhone* with *Follow on watch* does not show for a workout just started on the phone. Merely looking at a program day or a routine on the iPhone leaves the watch alone: only Start opens a workout. *Decided 2026-12-09 (the owner); until then the watch waited for the first set (the Live Activity's `hasWork` rule), which the Live Activity still follows.*

A workout counts as just started for **5 minutes** after its start (`WatchWorkout.freshStart` on the phone, `WorkoutView.freshStart` on the watch). An older workout new to the watch (the watch came into reach later, or the phone app was started again mid-workout) does not take the watch over: untouched, Start offers *Follow on watch*, and the watch takes it up by itself with its first set; the phone then calls `startWatchApp` once more only for a workout it had first seen untouched and old. A workout that opens on cardio goes to the watch at once at any age. Start on the watch opens it at once too.

- The watch wakes with a short card: *"Push A · started on iPhone"*, the heart-rate reading starting, and after 1–2 s the first set (W3). No tap is needed on the watch.
- From then on both devices show the same set. A set ticked on the iPhone moves the watch on (with a light haptic and the rest timer started on both); a set logged on the watch ticks on the iPhone. A sync glyph in the watch's status row is teal while the iPhone is linked, grey with a slash when it is not (W15).
- **Watch not available** (not worn, locked, out of range, app not installed): the iPhone says *"Apple Watch not available. Continuing on iPhone."* once, and the workout runs on the iPhone as today. If the watch becomes available later, *Continue on Apple Watch* on the iPhone's workout screen opens it.
- **iPhone setting** (Settings → Apple Watch): *Open workouts on Apple Watch*, on by default. Off means the iPhone never launches the watch app, but a workout started on the watch still shows on the iPhone. *Not built yet (2026-12-09): the phone always opens the watch app as above.*

---

## 3. "Did you do more?" — options

**Decided 2026-12-08: option B** (with C's rule for AMRAP and rep-range sets). A and C stay here as the record of what was weighed.

Previous or suggested values are to be taken by default and, at most, a quick question asked whether the lifter did more reps or more sets. Three options (mockups **Q-A**, **Q-B**, **Q-C**):

### Option A · Nudge before Done (no question at all)

The set screen is as W3. If the reps differed, the lifter turns the Crown **before** tapping Done; reps are the *default focus* on the set screen, so no tap on the number is needed. A turn shows *"9 (+1)"* in teal for a moment. Weight needs a tap first.

- **+** Zero extra screens; one tap when nothing changed; a correction is one Crown flick + one tap.
- **−** The Crown is live during the set: a bent wrist under a bar or the sleeve can turn it. Mitigation: changes only count when the screen is lit and the watch is raised; a light haptic per step makes accidental turns noticeable.

### Option B · Quick chips during rest (chosen 2026-12-08, replaced 2026-12-10 by the finish step W3·f)

Done logs the target immediately and starts the rest. The first 10 s of the rest screen show three large chips under the timer: **−1 · Same · +1** (and **More…** to open the Crown picker). *Same* is pre-selected; if nothing is tapped, *Same* stands. Tapping a chip corrects the logged set; the chips fade after 10 s (the set can still be edited from W9).

- **+** The set is logged the instant it ends (accurate times, honest rest). The question appears when the lifter is resting and looking at the watch anyway. Never blocks; ignoring it is the answer "as planned".
- **+** The Crown is not live during the set, so no accidental changes.
- **−** A correction of more than ±1 needs *More…*. Weight changes still go through W3 before the set (tap weight + Crown), which is the rarer case.

### Option C · Ask only when the plan gave a range or an AMRAP

Done logs; a question appears **only** for sets whose target is a range (*"8–10"*) or "as many as possible" (Greyskull `5+`, myo-reps): a Crown picker pre-set to the target, confirm with Done. All other sets never ask.

- **+** The question comes exactly where the number is genuinely unknown.
- **−** For fixed-rep sets a different result is not captured unless the lifter goes to W9 afterwards.

**Chosen: B, with C's rule folded in.** Use the chips on every working set (they cost nothing if ignored), and for AMRAP / range sets open the Crown picker directly instead of the chips, because there the plan cannot know the answer. "More sets" is covered by *Add a set* in the W4 menu, plus a chip *"+ set"* on the W8 next-exercise screen ("Do one more set of Incline DB Press?") when the progression rule says all sets hit the top of the range.

---

## 4. Health and heart rate

### Workout session on the watch

- The watch runs an `HKWorkoutSession` with an `HKLiveWorkoutBuilder` from Start to Save. This gives live heart rate, active calories, background running, wrist-down display, and the green workout indicator.
- **Rule (2026-12-08): every workout is saved to Health under the kind it really was.** Only a workout with lifting in it is *Traditional Strength Training*; a run is a run, a swim a swim, a treadmill session an indoor run. The session is started with this type from the beginning, so the watch's own sensors work the right way (GPS for outdoor runs, the stride model for indoor runs, lap counting in the pool).
- **Activity type and location** follow the phone's existing mapping (`healthTypeOf` / `healthTypeOfModality`) plus the location, which the phone does not write today:

| Workout | `HKWorkoutActivityType` | Location (`HKWorkoutConfiguration`) | Shows in Fitness as |
|---|---|---|---|
| Lifting (program day, routine, Smart; cardio inside a superset or circuit included) | `.traditionalStrengthTraining` | `.indoor` | Traditional Strength Training |
| Outdoor run | `.running` | `.outdoor`, GPS route saved | Outdoor Run |
| Treadmill | `.running` | `.indoor` | Indoor Run |
| Walk outside / on a treadmill | `.walking` | `.outdoor` / `.indoor` (chosen at start) | Outdoor / Indoor Walk |
| Outdoor ride | `.cycling` | `.outdoor`, GPS route saved | Outdoor Cycle |
| Stationary bike | `.cycling` | `.indoor` | Indoor Cycle |
| Air bike | `.highIntensityIntervalTraining` | `.indoor` | HIIT |
| Rower | `.rowing` | `.indoor` | Rower |
| Elliptical | `.elliptical` | `.indoor` | Elliptical |
| Stair climber | `.stairClimbing` | `.indoor` | Stair Stepper |
| Ski erg, jump rope | `.mixedCardio` | `.indoor` | Mixed Cardio |
| Pool swim | `.swimming` | `swimmingLocationType = .pool`, `lapLength` from the plan or asked at start (25 m default) | Pool Swim |
| Open-water swim | `.swimming` | `swimmingLocationType = .openWater`, GPS route | Open Water Swim |
| Hike | `.hiking` | `.outdoor`, GPS route | Hiking |
| Other (named sport) | the sport's type (`sportTypeOfName`: soccer, tennis, yoga, skiing…), else `.other` | as chosen | the sport |

- **Where the location comes from:** the modality already says it for most (treadmill, stationary bike, rower are indoor; outdoor run, outdoor ride, hike are outdoor). Walks and swims ask once at start (*Outdoor / Indoor*, *Pool / Open water*), defaulting to what the lifter chose last time.
- **Lifting and cardio on the same day** (2026-12-08: **separate Health workouts**): each stretch of one kind is its own Health workout, back to back. Push A followed by a 20-minute run is saved as *Traditional Strength Training* and then an *Outdoor Run* (or *Indoor Run* on a treadmill), so the run counts in Fitness's running totals with its own pace, route and heart rate. A bike warm-up before lifting becomes an *Indoor Cycle* the same way.
  - **When a new Health workout starts:** a cardio exercise with its own modality, done on its own, starts one, whatever its length. Cardio inside a superset or circuit with lifts (burpees between squat sets, a rower in a circuit) stays inside the strength workout.
  - **On the watch** the switch needs no tap: when the run starts (W12·t), the watch ends and saves the strength session and starts a running session with the right location in the same second, so there is no gap in heart rate. Going back to lifting after the cardio starts a new strength workout.
  - **In Sore Today it stays one workout** with one summary (W11); only Health sees the parts. Each Health workout carries the app's workout id plus its part number (see "No duplicates" below).
  - **The phone's own Health write changes the same way** for workouts done without the watch. Today `healthTypeOf` files any workout with lifting as one strength workout; it will split by the same rule, using each exercise's start and end times. That is a phone change in phase 2.
- **Phone-only workouts** get the same location data once the phone's own Health write learns it (today it writes only the type). That is a small change on the phone, part of phase 2.

### No duplicates in Health

The phone already writes every finished workout to Health (`HealthSync._writeWorkouts`, marked in `HealthLog` as `workoutWritten`). With a watch:

1. The watch saves the `HKWorkout` (it has the heart rate samples and calories; the phone cannot produce a better one).
2. The watch attaches metadata `HKMetadataKeyExternalUUID = <workout.id>` (the app's own UUID v7) to the first part and `<workout.id>:<n>` to each later part of a split workout (§4), plus `SoreTodayPart = n` and `SoreTodayKind = strength | running | …` for readability.
3. When the phone records the workout as finished, it checks Health for a workout of its own bundle source with each expected external UUID (one per part); if found it marks `workoutWritten` and does **not** write again.
4. If the watch session was never started (phone-only workout), nothing changes: the phone writes as today.

### Heart-rate zones

Five zones, like the zones of Apple's Workout app (2026-12-08: wanted on the watch and on the iPhone during cardio).

- **How they are computed (default, automatic):** from the **heart-rate reserve**, the gap between the maximum and the resting heart rate. Resting heart rate comes from Health (already read for readiness, `ReadinessInputs`; the 30-day median). Maximum heart rate is `208 − 0.7 × age` (age from Health's date of birth) until the lifter enters his own, or until a workout records a higher one, which then replaces it.
- **Bands** (share of the reserve added to the resting rate): Zone 1 50–60 %, Zone 2 60–70 %, Zone 3 70–80 %, Zone 4 80–90 %, Zone 5 90 % and above. Below Zone 1 counts as *Zone 1* on screen. Example: resting 55, maximum 185, reserve 130 → Zone 2 is 133–146 bpm, Zone 3 146–159, Zone 4 159–172, Zone 5 above 172.
- **Manual:** iPhone Settings → *Heart-rate zones* shows the five ranges and lets the lifter type the four boundaries, for example copied from the watch's Settings → Workout → Heart Rate Zones, so both apps say the same zone. As far as known, Apple does not let other apps read its own zone settings, so they cannot be copied automatically.
- **Colours** (same on watch and phone): Zone 1 blue `#5B8DB8`, Zone 2 green `#3CC57E`, Zone 3 yellow `#E8B429`, Zone 4 orange `#F07C2E`, Zone 5 pink-red `#FF4F8B`. The teal accent stays for buttons and the app itself.
- **The plan already speaks in zones:** a cardio segment's effort 1–10 maps to a zone (`zoneOfEffort`), so *"20 min easy, zone 2"* gets a bpm range the moment the zones exist. Nothing in the plan model changes.
- **Where they show:** W12 (bar and coloured HR), W12·h (zone page), W12·a (alert), P1 and P2 on the iPhone, the summary (W11·c: time in each zone as a 5-colour bar), and cardio stats on the iPhone (time in zone per week, *"on target"* share per session).

### Heart-rate source

Some lifters train with a chest strap connected to the iPhone over Bluetooth, so where the heart rate comes from is a setting.

- **iPhone Settings → Heart rate → Source** (screen **P3**):
  - **Automatic** (default): a connected chest strap first, else the Apple Watch, else none.
  - **Apple Watch** only.
  - **Bluetooth strap** only: *Find a strap* scans, the lifter taps one, it is remembered and reconnects by itself at the next workout. The row shows its name, connection state and battery (*"Polar H10 · Connected · 82 %"*), with *Forget*.
  - **None.**
- **Which straps:** any strap or armband that speaks the standard Bluetooth heart-rate profile (service `0x180D`, measurement `0x2A37`, battery `0x180F`): Polar H10, H9 and Verity Sense, Garmin HRM-Dual/Pro, Wahoo TICKR and most gym straps. No Polar app or account is needed. A strap paired with the phone is not available to another phone at the same time; the H10 allows two connections, so it can still talk to the gym's machine or a watch too.
- **The iPhone reads the strap itself**, through a Bluetooth plugin in the Flutter app; on iOS with the *bluetooth-central* background mode so readings keep coming with the screen locked (P2). The same code works on Android, so a strap gives Android users live zones long before a Wear OS app.

**How the sources combine:**

| Situation | Live display (watch, P1, P2) | Zones and stats in Sore Today | Heart rate in Health |
|---|---|---|---|
| iPhone + strap, no watch | strap | strap | the phone saves the workout **and** the strap's readings (source Sore Today, device name in the metadata) |
| Watch, no strap | watch | watch | the watch's own workout and readings, as today |
| Watch + strap paired **to the watch** (Settings → Bluetooth on the watch) | strap through the watch | strap | the watch's workout with the strap's readings; one source everywhere. **Recommended when both are worn**, to be confirmed in the build that a third-party workout session receives the paired strap's readings |
| Watch + strap paired **to the iPhone** | strap: the iPhone forwards each reading to the watch over the mirrored session; a small strap mark replaces the heart in the watch's status row | strap | the watch's workout keeps its wrist readings; the phone does **not** also save the strap's readings, so Health never has two heart rates for the same minutes |

- **Strap lost mid-workout** (battery, out of range): Automatic falls back to the watch within a few seconds and back to the strap when it returns, with one light haptic and the pill updating; nothing asks. *Bluetooth strap only* shows *"--"* and *"Strap disconnected"* until it reconnects; zone alerts pause meanwhile.
- **Lifting with a strap:** accurate heart rate at the end of each set and of each rest (§4, the two numbers per set), which a wrist reading under a bar often is not; useful later for the rest-time tip.
- **Later:** a strap also sends the time between beats (RR intervals). Stored, they give an HRV reading per session for readiness. Not in the first build; the data is simply not kept until then.

### Heart rate in the app afterwards

- The phone stores for each workout: average and max heart rate, time in zones 1–5 (as above), and per set the HR at the end of the set and at the end of its rest (two numbers, cheap).
- **Uses:** cardio sessions get `heartRate` filled automatically (`CardioMetric.heartRate`), and the session's zone time is compared with the planned segment zones (`zoneOfEffort`) → "on target" in cardio stats and a better effort estimate. Recovery: resting HR and HRV are already read from Health (`ReadinessInputs`); a high HR at the end of rests is a later input to readiness and to the rest-time tip ("your HR was still 140 at the end of rest; take 30 s more"). That tip is a later phase, not part of the first build.
- Calories: shown on the summary, stored with the workout; not used for anything else.

---

## 5. Architecture

### What has to be true

- The phone's SQLite database (Drift) stays the single source of truth for the plan and the log; the server sync (`sync_outbox`, UUID v7 row ids) stays unchanged.
- The watch never computes tips or progression. It receives "what to show" and sends "what happened".

### Options

| | A · Native SwiftUI watch app + WatchConnectivity (decided) | B · Standalone watch app talking to the API | C · Live Activity / Smart Stack mirror only |
|---|---|---|---|
| What it is | watchOS target in `app/ios`, SwiftUI, small Swift model; a native Swift layer on the phone (HealthKit session mirroring + WatchConnectivity) behind a Flutter platform channel | same watch app, but it reads the plan and writes sets over HTTPS to `api/` | iOS Live Activity (ActivityKit) shown on the watch Smart Stack automatically (watchOS 11+) |
| Logs sets on the watch | yes | yes | buttons only (App Intents), limited |
| Works with phone in the locker | yes, from the snapshot; syncs later | only with Wi-Fi/LTE and an account | no |
| HealthKit session, live HR | yes | yes | no |
| Needs login on the watch | no | yes (token transfer) | no |
| Effort | medium | high (auth, offline queue, conflicts with phone) | low |
| Conflicts | phone merges; watch events are append-only | two writers to the server for the same workout | none |

**Decided: A** (§6, item 11). C on its own is not built; its Live Activity is part of phase 4 (P2). B can be added later for "phone at home, LTE watch" without changing the screens.

### Starting from either device

- **Start on the iPhone:** the phone calls `HKHealthStore.startWatchApp(toHandle:)` with the workout's `HKWorkoutConfiguration` (type and location from §4). watchOS launches the watch app in the background-capable workout state and hands it the configuration (`WKApplicationDelegate.handle(_:)`); the watch starts the `HKWorkoutSession` (it owns the heart-rate sensor and the Health save) and mirrors it back. The watch app need not be open or even recently used. It must be installed, worn, unlocked and near the phone; otherwise the call fails and the phone continues alone (W16). The phone makes the call as soon as it first sees the workout open within 5 minutes of its start, with nothing logged yet (`WatchAppOpener`); the watch, opened or already open, takes the workout up from the phone's state under the same rule (`WorkoutView.goesToWatch`). A workout thrown away on the phone before anything is logged ends on the watch without saving anything to Health, even when that happens while its session is still starting.
- **Start on the watch:** the watch creates the workout id, starts the session and mirrors it; iOS wakes the phone app in the background (`workoutSessionMirroringStartHandler`, registered at app launch), and the phone creates the workout from its own plan with that id.
- Either way the workout row lives on the phone, under the id the starting device created, and server sync sees one workout.

### Live two-way channel during a workout

- **Session mirroring** (`HKWorkoutSession.startMirroringToCompanionDevice()`, iOS 17 / watchOS 10): while the workout runs, the watch's session has a mirrored copy on the phone. Both sides send small messages over it (`sendToRemoteWorkoutSession(data:)`), and the phone receives live heart rate and calories for its own workout screen. This is the fast path: a set logged on either device reaches the other in well under a second, and it keeps working while the phone is locked or the app is in the background, because the mirrored session keeps the phone app alive.
- **WatchConnectivity** carries everything outside a running workout (the Today snapshot, routines, the phone's settings) and is the fallback queue during one: if the mirrored session drops (out of range), events go into `transferUserInfo`, which delivers them in order when the devices meet again.
- **The Flutter phone app in the background:** the native Swift layer receives the watch's events first. When the Flutter engine is running it passes them straight to Dart over the platform channel, and the workout screen updates live. When it is not (the app was killed), the native layer appends them to a small queue file in the App Group and Dart applies the queue on the next start, before showing anything. So opening the phone always shows the latest state.
- **iPhones on iOS 15–16** (the phone app supports 15): no mirroring there, so the watch features are not offered on those iPhones (§6, item 22); the phone app works as today.

### Data flow in A

- **Phone → watch** (`updateApplicationContext`, latest state wins; plus `sendMessage` when reachable for instant updates):
  - `Today` snapshot: today's program day (resolved: `resolveRunDay` after week patches and slot changes), routines list (names, ids, first 5 exercises), active gym, the Smart workout if one was generated today.
  - `ActiveWorkout` view: for each exercise the `SetLine`s already resolved by the phone: type, index, target weight/reps/seconds/choice label, RIR only if `asksForRir`, previous, rest, superset group; substitutes top 5; units and the gym's weight steps for the Crown.
- **Phone → watch during a workout:** every set logged, edited or skipped on the phone goes to the watch as the same kind of event (below), followed by the refreshed `ActiveWorkout` view, so the watch moves on and its rest timer starts together with the phone's.
- **Watch → phone** (mirrored session when live, `transferUserInfo` as the queued fallback; delivered in order, survives app restarts): events, each with a UUID v7 and the watch's timestamp:
  - `workoutStarted {workoutId, source, startedAt}` (the watch creates the id when it starts),
  - `setLogged {workoutId, exerciseRef, type, index, weight|weightText, reps|seconds|meters, rir?, rest, loggedAt, hrEnd?}`,
  - `setEdited`, `setSkipped`, `setAdded`, `exerciseSwapped`, `exerciseSkipped`, `valuesSourceChanged {exerciseRef, source: suggested|last}` (W3·l),
  - `healthPartSaved {workoutId, part, kind, start, end, healthWorkoutUUID}` (one per Health workout of a split day, §4),
  - `workoutFinished {completedAt, hrSummary}`, `workoutDiscarded`.
- **Phone applies events** through the same repositories the workout screen uses (`WorkoutRepository`), so the `sync_outbox` triggers, tips and progression all work unchanged.

### No conflicts

- **One workout, many writers, append-only events.** A logged set is keyed by (workout, exercise, type, index) like on the phone. If the lifter logs the same set on both devices, the later `loggedAt` wins (the same rule the sync uses with `modifiedAt`); the phone UI shows it as edited.
- **Who is "driving"** does not matter: both devices show the same state; the phone pushes the new `ActiveWorkout` after every applied event, the watch replaces its view unless the lifter is mid-edit on it.
- **The phone ends workouts too.** Each state is the phone's whole picture, numbered, including "no workout open"; the watch drops an older state and ends its own workout when the phone has none (kept in Health when the phone finished it, dropped when it was thrown away). See "Reconciling" in [watch/protocol.md](watch/protocol.md).
- **Watch started offline:** the watch creates the workout id and logs sets locally; when the phone gets the events it creates the workout from the snapshot's plan with that id. If the phone has meanwhile started another workout, it asks the lifter once (keep both / merge into the phone's).
- **Server sync** only ever sees the phone's rows; the watch never talks to the server in A.

### What works offline (phone away)

Start today's program day or a cached routine, every set screen, rest timer, warm-up tips already computed, supersets, skip/add set, swap from the cached top 5, cardio with segments (outdoor GPS works on the watch alone), Health saving. Not offline: Smart workout generation, new tips after a deviation (the watch keeps the snapshot's next targets; a +1 rep does not change the next set's weight until the phone sees it), exercise media, editing plans.

### Live Activity (built in phase 4)

An iOS Live Activity for the running workout appears on the lock screen and in the Dynamic Island (P2): exercise, set and rest countdown for strength, zone, heart rate and segment time for cardio (fed by the mirrored session). On watchOS 11+ the system would also show it in the watch's Smart Stack; whether to keep it there while the watch app runs its own session is settled in the build.

### Wear OS later

A Wear OS app would be a separate Kotlin/Compose app using the **Data Layer API** (equivalent of WatchConnectivity) with the same event protocol, and **Health Services** `ExerciseClient` for live HR and the session (exercise types map like Health Connect's). Keep the event protocol in a shared, documented JSON schema (`docs/watch/protocol.md` at build time) so both watches speak the same language. Flutter on Wear OS is possible but round screens and the Crown/rotary input are poorly served; native is recommended there too.

### Build plan

| Phase | Delivers | Rough size |
|---|---|---|
| 0 · Decisions | this document agreed; Apple developer steps done | — |
| 1 · (dropped) | a Live Activity on its own; it is built in phase 4 as the lock screen P2 (§6, item 11) | — |
| 2 · Watch app, two-way | W1–W5, W3·l, W8, W11, W16; start from either device (`startWatchApp`, mirroring), live sync both ways, the phone's background queue; HKWorkoutSession, HR, Health types with location; Health de-duplication | medium–large |
| 3 · Full strength | W4 menu, W6 list loads/time sets, W7 warm-ups, supersets, W9, W10, AOD, complications (W13, W14) | medium |
| 3b · Strap on the iPhone | heart-rate source setting P3, Bluetooth strap on the phone, zones in the phone's own cardio screen; needs no watch, so it can also come **before** phase 2 | small–medium |
| 4 · Cardio | W12 with segments, GPS routes, swim, all modality types; heart-rate zones (settings, W12·h, W12·a, W11·c), the iPhone live view P1 and lock screen P2; strap readings forwarded to the watch; zones stored and used in cardio stats | medium–large |
| 5 · Phone away | snapshot + event queue offline (W15), conflict prompt | small–medium |
| 6 · Later | HR-based rest tip, standalone via API (option B), Wear OS | — |

### Apple developer steps

1. In the Apple Developer account, **Identifiers**: add an App ID `com.techcloud.soretoday.watchkitapp` (the watch app), with **HealthKit** capability. If a widget/complication extension is built: `com.techcloud.soretoday.watchkitapp.widgets`. For the Live Activity: a Widget Extension ID `com.techcloud.soretoday.widgets` on the phone app.
2. Enable **App Groups** (e.g. `group.com.techcloud.soretoday`) on the phone app, the watch app and the widget extensions (shared snapshot for widgets).
3. **Push Notifications** capability on the phone app if the Live Activity is updated remotely (not needed for local updates).
4. Regenerate provisioning profiles (or let Xcode's automatic signing do it once while signed in) for the new targets.
5. In **App Store Connect**: nothing new for the watch (it ships inside the iOS app), but the privacy declarations need Health data (heart rate, workouts) and, for outdoor GPS, location; the review notes should explain the watch Health use.
6. On the watch target in Xcode: HealthKit capability, `NSHealthShareUsageDescription` / `NSHealthUpdateUsageDescription`, **Background Modes → Workout processing**, and for outdoor routes `NSLocationWhenInUseUsageDescription`.
7. On the phone app (Runner) for the strap: `NSBluetoothAlwaysUsageDescription` and **Background Modes → Uses Bluetooth LE accessories**. Nothing to do in the developer portal; App Store privacy gains heart-rate data read from an accessory.

---

## 6. Decisions

All decided on 2026-12-08. Items 8–22 were the open questions of revision 2, accepted as recommended. Nothing is open before a build; new questions go to the end of this list.

### Product

1. **"Did you do more?"** — was option B (chips during rest); since 2026-12-10 replaced by the finish step (W3·f): wheels for reps and weight before the rest, OK logs.
2. **What Done pre-fills** — the suggested target by default, with last time one tap away on the set screen (W3·l), for the rest of that exercise.
3. **Phone in the locker** — today's program day and the 5 most recent routines run fully on the watch (phase 5); Smart workout needs the phone.
4. **Start on either device, always in sync** — starting on the iPhone opens the watch app by itself; starting on the watch shows on the iPhone; sets logged on either device appear on the other at once, and the iPhone shows the latest state whenever it is opened (W16, §5).
5. **Health types** — everything is saved to Health under the kind it really was; cardio-only workouts are never strength (§4).
6. **Lifting and cardio on the same day** — separate, back-to-back Health workouts (Strength, then Running…); one workout and one summary inside Sore Today (§4, W12·t).
7. **Heart-rate zones** — five zones as in Apple's Workout app, live on the watch (W12, W12·h) and on the iPhone during cardio (P1, lock screen P2), and time in zones after the session (§4).

### Details (accepted recommendations)

8. **Crown on the set screen** — not live until a value is tapped (W3).
9. **End of rest** — moves to the next set by itself, with an amber "over" counter; nothing asks to confirm (W5).
10. **Warm-ups** — one tap each by default, plus "Warm-ups done" in the long-press menu (W7).
11. **Architecture** — A: SwiftUI watch app, session mirroring during a workout, WatchConnectivity for the rest. No separate Live Activity phase 1; the Live Activity is built in phase 4 for the iPhone lock screen (P2). Standalone API (B) and Wear OS later.
12. **Minimum versions** — watchOS 10 on the watch; iOS 17 for the watch features on the iPhone, while the phone app itself keeps iOS 15.
13. **Exercise media on the watch** — none in phases 2–3; the name is enough.
14. **Watch UI** — dark only, teal accent from the phone.
15. **"Last time" as a global default** — no setting for now; the per-exercise tap (W3·l) covers it.
16. **Scope of the last-time switch** — this exercise only; the next exercise starts on the suggestion.
17. **iPhone setting "Open workouts on Apple Watch"** — on by default, in Settings → Apple Watch, once a watch is paired.
18. **Walk and swim location** — the last choice is remembered and pre-selected (W2·c).
19. **Heart-rate zones** — automatic from Health (heart-rate reserve) by default, manual boundaries in Settings.
20. **Out-of-zone alert (W12·a)** — on by default, only for segments with a target zone, after 20 s outside, at most once a minute.
21. **Zones steering the plan** — not yet: display and stats in phase 4, steering later with data from real sessions.
22. **iPhones on iOS 15–16** — no watch features there (follows from 12); the phone app works as today.

### Added after revision 3

23. **Heart-rate source** — a setting on the iPhone: Automatic (strap first, then watch), Apple Watch, Bluetooth strap, None (§4, P3). Any standard Bluetooth strap such as a Polar H10; works without a watch and on Android. When both a watch and a strap are worn, pairing the strap to the watch is recommended; a strap on the iPhone is forwarded to the watch for display.
