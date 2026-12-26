# App focus: Workouts or Wellness

*Status 2026-12-14: **design approved (all nine decisions at the end); all six slices are built**,
the choices the build made are listed under *Taken during the build*. Not every user wants to track
workouts, so there is a second way to use the app, wellness only. This document is the design. The mockups it names (e.g. **T1**) are not part of the public copy. It builds on [`WELLNESS.md`](WELLNESS.md) and changes nothing in
it; where this design changes it, it says so under Decisions.*

The app gets an **app focus**, asked once in onboarding and changeable in Profile:

- **Workouts**, optionally with Wellness: the app exactly as it is today.
  `Today · Workouts · Progress · [Wellness] · Profile`.
- **Wellness**: a wellness-only app. `Today · Wellness · Profile`. Today is rebuilt around the
  day's readiness, sleep and energy; nothing asks the user to plan or log training.

The focus decides **what the app shows, never what it keeps**. No record is deleted, hidden in the
data, or treated differently by sync, the API or MCP when the focus changes.

All copy is English. Not a medical device: the wording rules of `WELLNESS.md` apply to every new
screen here.

## Names

| Name | What it is |
|---|---|
| **App focus** | The preference `AppFocus { workouts, wellness }`. The row in Profile is called *App focus* |
| **Workouts focus** | `AppFocus.workouts`. Wellness on or off as today (`wellnessEnabled`) |
| **Wellness focus** | `AppFocus.wellness`. Wellness is always on; workout surfaces are hidden |
| **The three outcomes** | What onboarding can end in: *Workouts*, *Workouts + Wellness*, *Wellness* |
| **Surface** | Anything the user can see or reach: a tab, a Today card, a Profile row, a notification, a route |

"Focus" was chosen over "mode" (a mode sounds temporary and technical) and over "profile" (taken by
the tab).

---

## Part 1: The model

### 1.1 One enum next to the existing switch

```
enum AppFocus { workouts, wellness }      // domain/settings/app_focus.dart, pure Dart
prefs key: 'appFocus' = 'workouts' | 'wellness'
```

- Stored with the other preferences, under its own key, like `WellnessPrefs`.
- **Wellness focus implies Wellness on.** The effective switch is one pure getter,
  `wellnessActive = focus == wellness || wellnessEnabled`, and every place that reads
  `wellness.enabled` today (the tab bar's `visibleBranches`, Today's cards, the health reads of
  `WELLNESS.md` 1.6) reads that getter instead. *One rule in one place, so the two prefs can never
  disagree on screen.*
- Switching to Wellness focus also writes `wellnessEnabled = true`. *Then switching back to
  Workouts keeps the Wellness tab the user has been living in, unless they turn it off on the way
  (P4).*
- In Wellness focus the master **Wellness** switch on Profile → Wellness is replaced by a line
  *Wellness is this app's focus · Change*, which opens the focus sheet. *A switch that cannot be
  turned off must not look like one.*
- The tab bar becomes a pure function of both:
  `visibleBranches(focus, wellness)` → `[today, workouts, progress, wellness?, profile]` or
  `[today, wellness, profile]`. *Keeps `home_shell.dart` free of the rule and testable.*
- Rejected: a three-value enum `{workouts, workoutsAndWellness, wellness}`. *It would duplicate
  `wellnessEnabled`, which already exists, is synced in prefs and is read in many places; the
  two-value focus plus the existing switch gives the same three outcomes with no migration of the
  switch.*
- Rejected: a set of feature flags (`showWorkouts`, `showProgress`, …). *Nobody wants Progress
  without Workouts; flags would create combinations nobody designs or tests.*

### 1.2 Existing users

- No `appFocus` key → `workouts`. Nothing changes for anyone who installed before: same tabs,
  same Today, same Profile, no prompt. *The focus is a new door, not a new question for people who
  already use the app.*
- Onboarding left half-way (`resumeStep` stored) resumes as today, in Workouts focus, because the
  stored step names a workout question. A stored step that does not exist in the resumed flow
  falls back to the welcome.
- The one place an existing user meets the focus is the new *App focus* row in Profile (K1).

### 1.3 What the focus does not touch

The domain model stays generic: no entity, table, sync collection, endpoint or MCP tool
gains a focus field or behaves differently by focus. Workouts, routines, programs, cardio, body
weight, wellness days and check-ins are all kept, synced and served exactly as now. The focus is a
**UI preference only**; `domain/` reads it only in the pure functions that decide surfaces
(1.1), never in scoring, progression or sync.

---

## Part 2: Onboarding

### 2.1 Where the question sits

Right after Welcome, as the first question (**O2**). *Everything after it depends on the answer:
the training questions mean nothing to a wellness user, and asking them first would lose exactly
the people this feature is for.*

**Weak spot in the current flow, fixed here.** Welcome lists four workout features (program,
routines, smart workouts, progress) before anything is asked, which tells a wellness user on the
first screen that this app is not for them. Welcome becomes neutral (**O1**): the mark, one line
(*Train, rest and recover by your own numbers.*) and *Get started*. The four workout points move to
the Workouts option of O2, where they explain a choice instead of selling one side.

**Second weak spot.** The current Wellness guide opens with *What you get · Turn on Wellness / Not
now*, a yes/no the user would now have answered seconds earlier on O2. That page is dropped from
onboarding; it stays as the entry page of the guide offered later from Profile → Wellness.

### 2.2 The choice screen (O2)

Title *What do you want from Sore Today?* Two large cards, one selected:

- **Workouts** *Plan and log your training: programs, routines, progress.* Under it, while
  selected, an inline switch **Also track sleep and recovery** with one line *Readiness, sleep and
  energy from your watch or a morning check-in. Adds a Wellness tab.* Default **off**. *Opt-in
  matches the current guide's default; the switch sits under Workouts so it reads as an add-on,
  not a third app.*
- **Wellness** *Sleep, readiness and energy each day, without logging workouts.*

*Continue* is active once a card is selected (nothing is preselected, so the choice is a real one).
A line under the cards: *You can change this any time in Profile.*

### 2.3 The step sequence for each outcome

| Step | Workouts | Workouts + Wellness | Wellness |
|---|---|---|---|
| Welcome (O1, made neutral) | shown | shown | shown |
| **Focus (O2), new** | shown | shown | shown |
| Goal | shown | shown | skipped |
| Experience | shown | shown | skipped |
| Days | shown | shown | skipped |
| Place | shown | shown | skipped |
| Wellness guide: *What you get* | dropped (O2 decided) | dropped (O2 decided) | dropped (O2 decided) |
| Wellness guide: *Connect Apple Health / Health Connect* (O4) | skipped | shown | shown, worded for wellness |
| Wellness guide: *Check in each morning* (O5) | skipped | shown | shown, default on without a health source |
| **Sleep goal (O6), new** | skipped | skipped (default 8 h, Profile → Wellness) | shown |
| History (import from another app) | shown | shown | skipped |
| Start (program / routine / workout) | shown | shown | skipped |
| **Ready (O7), new** | skipped | skipped (the guide's closing line stays) | shown |

- Workouts: 8 screens (today's 8 with the guide swapped for the focus question). Workouts +
  Wellness: 10. Wellness: 6 (Welcome, Focus, Connect, Check-in, Sleep goal, Ready). *The wellness path is the shortest
  because the app needs almost nothing from the user before the first morning.*
- The progress bar counts the steps of the chosen path, recomputed when the focus changes on O2.
- **Connect (O4)** in Wellness focus says *Sore Today reads your sleep, heart rate, HRV and
  activity. Nothing is written back.* and asks the read types only; writing workouts and body
  weight is asked later, the first time it is needed. *A wellness user should not be asked to grant
  workout writes they will never use.*
- **Check-in (O5)** in Wellness focus is on by default when O4 was skipped, with the line *Without
  a watch, the check-in is how Sore Today knows your night.* With a source connected it is offered
  like today (*Turn on* / *Skip*). In both focuses O5 carries the check-in reminder switch
  (*Remind me at 8:00 am*, off by default; Decision 1).
- **Sleep goal (O6)**: the existing sleep goal sheet as a step: 6–10 h in 15-minute steps, default
  8 h, one line on what it changes (*Sleep needed and your bedtime each evening.*). *The one number
  every wellness card uses, and the only setup that improves the first morning.*
- **Ready (O7)**: what happens next, as three short lines with a state each: *Reading 90 days of
  sleep and heart data* (progress while the backfill of `WELLNESS.md` 1.4 runs, or *Not connected*),
  *First check-in tomorrow morning* (or *Off*), *Your normal takes about a week* (baseline,
  1.5). Then *Open Today*. *Sets the expectation that the numbers grow over days, so an empty first
  Today does not read as broken.*
- Birth year is **not** asked; the biological age card asks for it when it is first shown.
  *Onboarding asks only what the first week needs.*
- Answering O2 sets `guideSeen = true` in every outcome. *The* New: Wellness *card on Today is for
  people who installed before Wellness existed, never for someone who just answered the question.*

---

## Part 3: Wellness focus, Today

### 3.1 The rule for Today vs Wellness

| | **Today** | **Wellness tab** |
|---|---|---|
| Question it answers | *How am I today, and what should I do about it?* | *How am I doing over time, and why?* |
| Time span | Today and last night; a 7-day glance at most | Days, weeks, months |
| Actions | Check in, log weight or an activity, see tonight's bedtime | None that create data, except filling in a past day's check-in |
| Numbers | Today's scores, each once | Trends, history, every biomarker, biological age, detail pages |

A number appears on both only as a link: Today's hero opens the same Readiness page the tab uses;
the tab never repeats today's hero. *Without one rule the two tabs drift into two copies of the
same dashboard.*

### 3.2 Today, top to bottom

1. **Day hero** (replaces the workout hero). The date; the Readiness dial, big, with its band;
   under it three facts: *Sleep 82 · 7 h 12 min*, HRV arrow, night heart rate arrow; one advice line
   for the day (3.3). While today's check-in is unanswered, the hero carries **Check in** (*Add how
   you feel*) under the number, as `WELLNESS.md` 3.3 already does for the Today card. Tap → the
   Readiness page. With only a Sleep score, the Sleep dial takes the dial's place.
2. **Energy**: now and *By tonight* (`WELLNESS.md` part 7), compact.
3. **Tonight**: *In bed by 10:50 pm for 8 h 24 min* (sleep needed, 2.2) and the sleep debt.
   New card, from numbers the app already has. *In a wellness app the evening is the one decision
   the user controls; give it a card.*
4. **Activity today**: steps and active energy from the health store; workouts the health store
   imported (*Run · 32 min · Apple Health*) with today's Strain so far; a quiet link **Log an
   activity** that opens the existing cardio log sheet for a past session (no live tracking).
   Hidden when there is nothing and no health source.
5. **Body**: the check-in's soreness answer, the muscles the recovery model holds as recovering
   (only when the training log has sessions in the last 7 days), and the latest body weight with
   **Log weight**.
6. **This week**: seven days, each with its Readiness dot and hours asleep. Tap → Wellness tab.
   *Replaces the week strip, which shows planned workouts.*

Hidden in Wellness focus: the workout hero and its states, *Do something else* / *Train anyway* /
*Start empty*, routines, Getting started, the week strip, the plan check, the context card, the
import-from-app row, the in-progress bar, the Low-day choices (*Go lighter*, *Move it*), the
*New: Wellness* card.

### 3.3 The advice line in Wellness focus

The rules of `WELLNESS.md` 3.4 assume a planned session. In Wellness focus there is none, so the line
speaks about the day, from the same bands, first that applies:

| Case | Line |
|---|---|
| Body signals off (3.1 warnings) | *Your body is signalling strain. Keep today easy and sleep early.* |
| Low | *Low readiness. A light day and an early night help most.* |
| Load *Overreaching* | *A big week behind you. Recovery is the priority today.* |
| Sleep debt over 2 h | *You're short on sleep. Aim for bed by 10:20 pm.* |
| High after two Moderate or Low days | *Back to high. A good day for a harder effort.* |
| otherwise | none |

Same rule order, new copy; the domain function takes the focus as an argument and returns a line
id. *The logic stays one function; only the wording forks.*

### 3.4 States

| State | What Today shows |
|---|---|
| **T1** Morning, watch data, check-in open | Hero with the number and **Check in**; Energy; Tonight; Activity (steps so far); Body; This week |
| **T2** Afternoon, checked in, a run imported | Hero with the number and the advice line; Energy drained; Tonight; Activity with the run and Strain; Body; This week |
| **T3** First day, nothing yet | Hero becomes *Your first morning is tomorrow*: what fills in when (the O7 lines, live), **Check in now** if the check-in is on (it can log last night); Activity if steps arrived |
| **T4** No health source, check-in on | Hero from the check-in (a logged Sleep and Readiness, `WELLNESS.md` 2.5); a card *Connect Apple Health for measured sleep and heart data* with *Connect* and *Not now* (gone for 30 days after *Not now*) |
| **T5** No health source, check-in off | Hero becomes *Choose how Sore Today learns about your day*, with the two options as buttons. Nothing else but Body (weight). *Wellness focus with no input has nothing to show; say so and offer the fix instead of empty cards* |

---

## Part 4: Wellness focus, Wellness tab

The tab keeps its name and icon. Its content changes from *today's dashboard* to **trends and
history** (**W1**), because Today now carries the day (3.1):

1. **Range**: 7 days · 30 days · 90 days · 6 months (the ranges of `WELLNESS.md` part 8).
2. **Scores**: Readiness and Sleep as lines with the normal band, Strain as bars; each opens its
   existing detail page.
3. **Sleep**: average asleep against needed, bedtime and wake time consistency (a dot per night),
   the sleep bank.
4. **Check-in**: soreness, rested and stress lines.
5. **Biomarkers**: the existing tiles with the 7-day average and the normal range.
6. **Body**: body weight trend (the existing tile, moved up from Biomarkers into its own row so
   it opens Body weight with measurements and photos).
7. **Training load**: only when the log has sessions (imported or logged), as now.
8. **Biological age**.
9. **Days**: a list of past days, newest first (Readiness dot, Sleep, check-in yes/no); a tap
   opens the **Day** page (**W2**), which is today's pager view as a pushed page, with *Add check-in*
   for a day without one.

Removed from the tab in Wellness focus: the three dials, the advice line, the check-in card, Energy
(all on Today).

*In Workouts focus the Wellness tab stays exactly as built.* Whether Workouts + Wellness should get
the trends tab too is decided: later, once it proves itself here (Decision 3).

---

## Part 5: Profile

### 5.1 The App focus row

The second row of Profile in both focuses, under Account: **App focus**, value *Workouts*,
*Workouts + Wellness* or *Wellness*. *High enough to find, under Account because it changes the
whole app, not one setting.* Tap → the focus sheet (**P2**, **K1**).

### 5.2 Sections by focus

| Profile section | Workouts | Workouts + Wellness | Wellness |
|---|---|---|---|
| Account (sign-in, sync, MCP and API on the web) | shown | shown | shown |
| **App focus, new** | shown | shown | shown |
| Training profile | shown | shown | hidden |
| Gyms | shown | shown | hidden |
| Reminders: workout, week plan, keep awake | shown | shown | hidden |
| **Check-in reminder** (Decision 1), off by default | hidden (no check-in) | shown | shown |
| Wellness (the settings page) | shown, master switch off | shown | shown, master switch replaced (1.1) |
| Body: birth year, body weight and measurements | via Progress | via Progress / Wellness | **shown as its own section** |
| Data: backup, export, restore | shown | shown | shown |
| Data: import from another app | shown | shown | hidden |
| Heart rate (source, strap, zones) | shown | shown | hidden; zones stay automatic from birth year |
| GPS | shown | shown | hidden |
| Appearance | shown | shown | shown |
| Units | shown | shown | shown: weight and distance only |
| Rest timer | shown | shown | hidden |
| Workout (extra sets, progress tips) | shown | shown | hidden |
| Plates | shown | shown | hidden |
| Program (schedule) | shown | shown | hidden |
| Exercises (library row) | shown | shown | hidden |
| About | shown | shown | shown |

Inside **Profile → Wellness** in Wellness focus: group *On Today* loses *Readiness adjusts
suggestions* (there are no suggestions) and gains *Tonight* and *Activity today* switches; *Training
load* and *Muscle recovery* say *Shown when you have logged or imported activity*.

**Weak spot fixed.** Body weight today is reached only from Progress and from a Biomarkers tile;
with Progress hidden it would be one tap from nowhere obvious. Wellness focus gives it a Profile
section and a Today card (3.2 item 5).

### 5.3 The focus sheet and switching

**P2** The sheet: the two cards of O2 with the current one marked, the Wellness switch under
Workouts showing its current state, and **Switch** (active only when something changed).

**P3** Switching to Wellness: a confirmation dialog.

> **Switch to Wellness?**
> The Workouts and Progress tabs will be hidden. Your workouts, routines, programs and history stay
> saved and keep syncing. Switch back any time and everything is where you left it.
> *Nothing is deleted.*
> **Switch** · Cancel

**P4** Switching to Workouts: no dialog (nothing disappears), but the sheet shows the switch *Keep
the Wellness tab*, on. *Leaving Wellness focus should not silently remove the tab the user has
been using.*

**P5** While a workout is in progress the switch to Wellness is refused with *Finish or discard the
workout in progress first.* and a button to open it. *The in-progress bar and the workout screen
live in the tabs that would disappear; refusing is simpler and safer than keeping a hidden session
alive.*

---

## Part 6: What happens to everything when the focus changes

Data is never deleted, only surfaces hide. Switching back restores every surface as it was.

| Thing | Into Wellness focus | Back to Workouts focus |
|---|---|---|
| Workouts, routines, programs, history, PRs | kept, synced; not shown | shown as before |
| Workout in progress | switch refused (P5) | n/a |
| Active program and its week | kept as it is; nothing advances without workouts, and the program does not "miss" days by itself | resumes where it stood; the existing *missed days* handling applies as after any break |
| Workout and week-plan reminders | not scheduled while in Wellness focus; their settings kept | scheduled again from the stored settings |
| Rest timer, live cardio, GPS | unreachable (no workout can start) | as before |
| Health store: write workouts, body weight | body weight writes as before; workout writes have nothing to write | as before |
| Health store: imported workouts (runs from the watch) | still imported into the log; they feed Strain and Today's Activity | shown in history like now |
| Cardio logged with *Log an activity* | saved as an ordinary cardio session | shown in history like any other |
| Body weight | logged and shown (Today, Wellness, Profile) | as before |
| Wellness days, check-ins | unchanged | unchanged |
| Exercise library, gyms, plates | kept, unreachable | as before |
| Backup and export | full file in both focuses, workouts included | same |
| Sync | unchanged: every collection syncs in both focuses | unchanged |
| REST API and MCP | unchanged: every resource and tool answers in both focuses | unchanged |
| Watch app (not built yet) | the watch offers no *Start workout*; it may show the day's Readiness later | as designed in `WATCH_APP.md` |
| Deep links and notifications into hidden routes | open Today instead | open as usual |
| The `appFocus` preference | stored with prefs, follows prefs sync (Decision 4) | same |

---

## Part 7: Edge cases

- **Wellness focus with no health source.** Works on the check-in alone (logged Sleep, Readiness,
  Energy, stress). With the check-in also off, Today is the setup hero of T5 and the Wellness tab
  shows only Body and, if any, training load. *Never an empty dashboard.*
- **Body weight** stays fully reachable in Wellness focus: Today's Body card (latest value, *Log
  weight*), the Wellness tab's Body row, Profile → Body. All three open the existing Body screen.
  *Weight is wellness data for most people who pick this focus.*
- **Steps and active energy** are shown on Today's Activity card and as biomarker tiles; still not
  scored (`WELLNESS.md` 1.1).
- **Cardio** in Wellness focus: imported sessions count and show; a past session can be logged by
  hand with *Log an activity*. Live tracking (GPS, zones on screen, intervals) is not offered: it
  is a workout feature, and the *Log an activity* sheet says *Track it live in Workouts focus*.
  *Keeps the focus honest without trapping someone who just went for a walk.*
- **Muscle recovery and training load** need the training log. In Wellness focus they appear only
  when the log has sessions (imported or logged); otherwise their switches show *Shown when you have
  logged or imported activity*.
- **A user switching from Workouts with a long history** keeps Strain, load and muscle recovery
  working from that history; nothing resets.
- **Readiness adjusts suggestions** has no effect in Wellness focus and its row is hidden; the
  stored value is kept for the way back.
- **Smart (generated) workouts and the gym picker** are unreachable; their data is kept.
- **Second device.** The focus follows prefs sync (Decision 4): a tablet switches with the phone,
  and a device can still change it locally.
- **Onboarding on a device that restores a backup or signs into an account** with workouts: the
  focus question is still asked; choosing Wellness with a workout history is allowed and loses
  nothing.

---

## Decisions (2026-12-14)

All nine recommendations were approved as written.

1. **Check-in reminder: yes.** One notification, *Check-in reminder*, off by default, offered on
   O5 (*Remind me at 8:00 am*), in both focuses, and set later in Profile → Wellness. *In Wellness
   focus nothing else brings the user back each morning, and the check-in is the daily habit.*
   **This overrides decision 10 of `WELLNESS.md`** (*no check-in reminder*) and the line *No
   notification in this version* in its 6.2; see *Doc changes the implementation must make*.
2. **Welcome is neutral.** O1 drops the four workout points; they move to the Workouts card on O2.
   *A wellness user should not be told on screen one that the app is not for them.*
3. **Trends tab first in Wellness focus only.** Once it proves itself, it replaces the dials tab in
   Workouts + Wellness too, and the dials' remaining role moves to Today's card. *Ship the smaller
   change first; Workouts focus stays exactly as it is.*
4. **The focus syncs** with the other preferences, so a tablet and the future web portal show the
   same app; a device can still change it locally. *One account, one app.*
5. **No live cardio in Wellness focus.** Log by hand or import from the watch; revisit if wellness
   users ask for walks with GPS. *Live tracking is a workout feature (Part 7).*
6. **The tab stays *Wellness*** in both focuses. *The name does not change with the focus, and help
   text stays one.*
7. **No workout writes asked in Wellness focus.** Read-only until a workout is logged by hand, then
   ask once. *Do not ask for permissions the user will not use.*
8. **Tonight and Activity today are Wellness focus only** for now, behind their own switches.
   *Workouts focus stays exactly as it is.*
9. **No app change for the store.** The listing mentions both focuses. *The name and icon stay; the
   listing sets the expectation.*

### Doc changes the implementation must make

- `docs/WELLNESS.md`: decision 10 (*No mood question, no check-in reminder*) becomes *No mood
  question*; 6.2 *No notification in this version* points to the check-in reminder of this
  document; *Not in this version* drops *check-in reminders*. Made in slice 6, not before.

### Taken during the build

Choices the build had to make where this document said nothing.

- **Readiness on Today in Wellness focus** (slice 5): the switch is hidden in Profile → Wellness and
  the Day hero always shows, because in Wellness focus the hero *is* Today. The *Sleep and
  Readiness scores* switch still hides its numbers (the hero then falls back as in 3.4). The stored
  value stays and applies again in Workouts + Wellness.
- **The score trends' normal band** (slice 5): for each day, the mean ± one standard deviation of
  the 28 days before it, once 7 of them have a score; without that the chart has no band.
- **Days list** (slice 5): past days only (today is on Today), from the first day with data inside
  the range, newest first, gap days kept as *No data*. The whole row opens the Day page, so it has
  no separate *Add* link; a missed check-in is filled in there.
- **Muscle recovery** (slice 5) stays on the trends next to Training load, so no page becomes
  unreachable; both show only with logged or imported activity.
- **Energy *By tonight* in Wellness focus** (slice 5): counts today's activity so far, not training
  still planned.
- **Where the check-in reminder lives** (slice 6): in Profile → Wellness, group *Connections*,
  right under *Daily check-in*: a switch *Check-in reminder* and a *Remind at* time (8:00 AM until
  changed), as the workout reminder has them. Shown in Workouts + Wellness and in Wellness focus,
  absent in Workouts focus without Wellness. While the daily check-in is off both rows are greyed
  and say *Goes off while the daily check-in is on.*; the stored switch is kept. Decision 1's
  *Profile → Wellness* was followed rather than the mockup's row on the Profile page itself.
- **When it goes off** (slice 6): at the set time on every day while Wellness is active, the daily
  check-in is on and the reminder is on; not on a day whose check-in is answered or put away with
  *Not today*. It uses the workout reminder's machinery (7 days set ahead, set again whenever a
  check-in is saved or a setting changes), so like the workout reminder it stops after a week
  without the app being opened. Text: *Morning check-in* · *How do you feel today? Three quick
  questions.*
- **The reminder's settings stay on the phone** (slice 6), like the workout reminder's
  (`deviceOnlySettings`): notification permission and times are the device's. The focus itself
  still syncs (decision 4).
- **O5's switch** (slice 6) is kept the moment it is turned on (after the system allows
  notifications); a refusal leaves it off without a message. If the check-in is then skipped, the
  stored switch stays on but nothing goes off until the check-in is turned on. In Profile a refusal
  shows the workout reminder's message (*Notifications are off for Sore Today…*).
- **The biological age card without a birth year** (slice 6) says *Add it in Profile, under Body.*
  wherever Profile has no heart rate section (Wellness focus); Workouts focus keeps *Add it where
  your heart rate zones are set.*

## Proposed implementation slicing

No code here; each slice ships with its tests and leaves the app working.

1. **Focus model.** `AppFocus` in `domain/settings/`, the prefs key and its default, the
   `wellnessActive` getter replacing reads of `wellness.enabled`, `visibleBranches(focus, wellness)`
   and the three-tab bar, the route guard for hidden routes, reminders not scheduled in Wellness
   focus. Tests: migration default, every surface rule, the tab list per outcome.
2. **Profile.** The App focus row, the sheet, the confirm dialog, the in-progress refusal, *Keep the
   Wellness tab*, sections hidden by focus, the Body section, the master-switch line.
3. **Onboarding.** Steps as a list computed from the focus instead of the enum's index order
   (`OnboardingFlow.next/back` today step through `OnboardingStep.values`), the neutral Welcome, O2,
   the wellness wording of O4 and O5, the Sleep goal and Ready steps, `guideSeen` on answer.
4. **Today in Wellness focus.** The Day hero and its five states, the day advice copy table, Energy,
   Tonight, Activity today with *Log an activity*, Body, This week.
5. **Wellness tab in Wellness focus.** Range picker, score trends, sleep consistency, check-in
   lines, Body row, Days list and the Day page.
6. **Check-in reminder** (Decision 1): the notification, its row on O5 and in Profile → Wellness,
   off by default, both focuses, and the `WELLNESS.md` changes listed under Decisions.

Slices 1–4 are the smallest release a new wellness user should see: without slice 4, Today in
Wellness focus would still lead with a workout hero. Slices 5 and 6 can follow. Slice 1 alone can
ship hidden (no way to pick Wellness yet) to land the getter refactor early.
