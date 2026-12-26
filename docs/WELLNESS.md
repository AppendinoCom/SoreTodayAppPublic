# Wellness: sleep, readiness and training load

*Status 2026-12-14: all eight slices of the build order are built and merged (foundation, tab and
strain, check-in, Sleep, Readiness, Energy and stress, biomarkers and biological age, server), and
part 11 (Readiness → plan) is built on its own branch in six slices, waiting to be merged. Parts
6–10 were planned on 2026-12-13 from a second reference, an app that scores from a typed morning
check-in. Written after a study of Bevel (help.bevel.health, bevel.health/blog). Bevel publishes
what goes into each of its scores, not the formulas; every formula, weight and threshold below is our own and a starting value to tune on real
data.*

Wellness turns what the phone's health store knows (sleep, heart rate variability, resting heart
rate and the like) and what the training log knows (sets, cardio) into three numbers for the day,
**Sleep**, **Readiness** and **Strain**, and into advice on today's training. A short morning
check-in (part 6) adds how the body feels and stands in where there is no wearable. All of it is
optional: each number has its switch, and each is hidden where its data is missing.

Not a medical device. No text may diagnose, name an illness or tell the lifter to see or not see a
doctor.

## Names

| Name | What it is | Needs |
|---|---|---|
| **Sleep** score, 0–100 | How good last night's main sleep was | A wearable or app that writes sleep |
| **Readiness** score, 1–100 | How recovered the body is this morning, against the lifter's own normal | Night HRV or night heart rate, plus a baseline |
| **Strain**, 0–100 | How much training today took | The training log only |
| **Training load** | The last 7 days of training against the usual week | The training log only |
| **Muscle recovery** | The existing map of fresh and tired muscles (`domain/recovery/`) | The training log only |

The app already calls the muscle map *Recovery*. The whole-body morning score is therefore
**Readiness**, never "Recovery", so the two are not confused. On the Wellness tab the muscle map is
titled *Muscle recovery*.

## Where the code goes

- `app/lib/domain/wellness/`: pure Dart, no I/O, no Flutter. Night summary, baselines, the three
  scores, training load, the advice rules. Time and settings come in as arguments.
- `app/lib/data/wellness/`: reads from `HealthStore`, the `wellness_days` table, providers.
- `app/lib/features/wellness/`: the tab, the detail pages, the Today card.
- `HealthStore` (`domain/health/health_store.dart`) gains the reads of part 1.
  `PluginHealthStore` implements them over the `health` plugin (14.x).

`ReadinessInputs` and `readinessDays` (resting heart rate for the heart-rate zones) stay as they are.

---

## Part 1: Health data foundation

### 1.1 What is read

| Signal | iOS (Apple Health) | Android (Health Connect) | Used for |
|---|---|---|---|
| Sleep stages | `SLEEP_ASLEEP`, `SLEEP_LIGHT`, `SLEEP_DEEP`, `SLEEP_REM`, `SLEEP_AWAKE`, `SLEEP_IN_BED` | the same without `SLEEP_IN_BED`, plus `SLEEP_AWAKE_IN_BED` and `SLEEP_OUT_OF_BED` (read as awake) and `SLEEP_SESSION` (the sleep itself where an app wrote no stages) | Sleep, the night window |
| Heart rate | `HEART_RATE` (read today) | same | Night heart rate, heart rate dip |
| Resting heart rate | `RESTING_HEART_RATE` (read today) | same | Fallback for night heart rate |
| HRV | `HEART_RATE_VARIABILITY_SDNN` | `HEART_RATE_VARIABILITY_RMSSD` | Readiness |
| Respiratory rate | `RESPIRATORY_RATE` | same | Readiness warning |
| Blood oxygen | `BLOOD_OXYGEN` | same | Readiness warning |
| Temperature | `SLEEP_WRIST_TEMPERATURE` | `SKIN_TEMPERATURE` | Readiness warning |
| Steps, active energy | `STEPS`, `ACTIVE_ENERGY_BURNED`, as the store's own day totals (a phone and a watch counted once) | same | Shown on the day; not scored in v1 |
| VO₂ max | `VO2_MAX` | same | Shown as a trend; not scored |

All read-only. Nothing new is written to the health store.

Known limits, to state in the UI where they bite:

- **HRV is not the same number on the two platforms.** Apple Health stores SDNN, Health Connect
  RMSSD. Each day's HRV carries its kind (`sdnn` / `rmssd`); a baseline is built from one kind only.
  Readiness compares the lifter with their own normal, so either works; the raw value is labelled
  with its kind and never compared across lifters or platforms.
  Later option: compute RMSSD on iOS from Apple's beat-to-beat series through a native channel. Not
  in v1.
- **Android depends on the wearable's app.** Some write HRV, breathing rate or stages to Health
  Connect and some do not. Every score must work with whatever subset arrives (1.5).
- **Health Connect history.** Health Connect returns only the 30 days before the first grant unless
  the app holds `READ_HEALTH_DATA_HISTORY` (the app's own records are not limited). The permission
  exists where Health Connect has the history feature (Android 15, Android 14 with SDK extension 13,
  a recent Health Connect app on Android 13 and lower); the plugin checks it with
  `isHealthDataHistoryAvailable` / `isHealthDataHistoryAuthorized` and asks with
  `requestHealthDataHistoryAuthorization`, a second Health Connect sheet after the main request. The
  manifest declares it. The app asks for it with the master switch and with *Allow sleep and heart
  data*; without it the backfill simply finds 30 days and the baseline starts from those.
  *(Settled 2026-12-13 from the `health` 14.0.0 README and `health_connect_features.dart`.)*
- **`SKIN_TEMPERATURE` on Android is a deviation, not degrees.** Health Connect's
  `SkinTemperatureRecord` stores deltas from a device baseline, with an optional absolute baseline
  that is often missing; the plugin returns a `SkinTemperatureHealthValue` with `temperatureDelta`.
  The app stores it as the deviation (`temperatureKind: deviation`), Apple's wrist temperature as
  degrees (`temperatureKind: celsius`), and a baseline uses one kind only. The warning of 3.1 reads
  "above the mean", so it works on either. It exists only where `isSkinTemperatureAvailable` is
  true (the same Health Connect feature level as the history permission); elsewhere it is not asked
  for. *(Settled 2026-12-13 from `skin_temperature_health_value.dart`.)*
- Apple Health cannot be read while the phone is locked and never says which reads were refused:
  "nothing came back" is the only sign.

### 1.2 The night

Stage samples of one source are merged into **sleep sessions**: spans less than 30 minutes apart
belong to one session. Where several sources wrote the same night (a watch and a phone), the night
uses the one source with stage data and the most time asleep; sources are never added together.

- **Main sleep** of day D: the longest session that ends on D (a session ending after 18:00 belongs
  to D+1, as `sleepByNight` does today), at least 3 hours asleep.
- **Naps**: the other sessions of D of at least 15 minutes. They count for the sleep bank (2.3),
  not for the Sleep score.
- **Night window**: main sleep's first asleep moment to its last.
- Without a main sleep the day's naps come from the source with the most time asleep.

`NightSleep`: start, end (the session's first and last sample, in-bed and awake time at its ends
included), the night window (`asleepFrom`, `asleepTo`), minutes asleep, in bed (start to end, awake
time included), deep, REM, light, awake (in bed less asleep), the number of awakenings (gaps of 5
minutes or more between asleep spans inside the window), `hasStages` (false when the source wrote
only "asleep") and the source.

### 1.3 The day's values

One `WellnessDay` per calendar day, built from the night that ended on it:

| Field | Rule |
|---|---|
| `sleep` | The `NightSleep`; `null` without a main sleep |
| `naps` | Minutes napped |
| `hrv`, `hrvKind` | Mean of the HRV samples inside the night window; `null` without one |
| `nightHr` | Mean heart rate inside the night window, at least 10 samples; else the store's resting heart rate of the day (`restingKind`: `night` / `store`) |
| `dayHr` | Mean heart rate of the previous day between waking and sleep, workouts left out, at least 30 samples |
| `respiratoryRate`, `spo2`, `temperature`, `temperatureKind` | Mean of the samples inside the night window; temperature in degrees (`celsius`, iOS) or as a deviation from the device's baseline (`deviation`, Android), one kind a day |
| `steps`, `activeEnergy`, `vo2max` | Day totals / latest value |

Values outside a plausible range are dropped before averaging: HRV 5–250 ms, night heart rate
30–120 bpm, respiratory rate 6–30 per minute, SpO₂ 70–100 %. Added in the build, only to drop
sensor glitches: day heart rate 30–220 bpm, wrist temperature 25–43 °C, temperature deviation
±5 °C. `dayHr` starts at the end of the previous main sleep, or 16 hours before the night's first
asleep moment when there was none.

### 1.4 Storage and refresh

- Table `wellness_days` (Drift): `id` = the day (`YYYY-MM-DD`), the `WellnessDay` as JSON,
  `updated_at`. The app computes every score from the stored days with pure functions, so a formula
  change applies to history at once.
- On turning Wellness on: read back 90 days and fill the table. People with history get a baseline
  immediately.
- On every health sync (app start, app to the front): re-read the last 3 days (a ring or a watch
  often syncs late) and write a day only when its content changed; older days stay as stored.
- A failed read (the store reports an error, the phone is locked) is not the same as no data: the
  stretch it belongs to writes nothing and the pass stops there, newest stretch first. The 90-day
  read counts as done only after a pass without a failed read; until then the next sync reads it
  again. A store with no data at all finishes it like any other.
- Turning the health integration off stops the reading and hides the scores. The stored days stay:
  they are the lifter's history. *Delete wellness data* (5.3) removes them.
- The table is local-first like everything else and goes to the server only under 1.7.

### 1.5 Baselines

For HRV (natural log of the value), night heart rate, respiratory rate, SpO₂ and temperature:

- Window: the 60 days before today, today left out, same `hrvKind` / `restingKind` /
  `temperatureKind` as today's value (as the latest value's when today has none).
- `mean` and `sd` of the window. The standard deviation is never below a floor, so a quiet fortnight
  cannot turn a small change into an alarm: ln HRV 0.08, heart rate 1.5 bpm, respiratory rate 0.4,
  temperature 0.15 °C, SpO₂ 0.5.
- **Learning**: 7 to 20 valid nights. The score is shown with "Learning your normal"; `sd` is at
  least the default (ln HRV 0.15, heart rate 2.5 bpm).
- **Ready**: 21 nights or more.
- Fewer than 7 nights: no baseline, the signal is shown as a plain value without an arrow.
- **Normal range** shown on tiles and charts: `mean ± 1 sd`. For HRV the chart converts back from
  the log.
- **Trend**: the mean of the last 7 days against the baseline. "Below your normal" when it is more
  than 0.5 sd under the mean (for heart rate: over).

### 1.6 Access and switches

- The existing switch *Sync with Apple Health / Health Connect* stays the switch for the health
  store; since 2026-12-13 it sits in the Wellness settings category (5.3), under the **Wellness**
  switch that covers the whole feature.
- Lifters who turned it on before Wellness existed have not granted the new types. The Wellness tab
  shows one *Allow sleep and heart data* button that asks for them; nothing is asked at app start.
  Until the tab exists (slice 2) the same question is a row under the master switch in Profile →
  Health. Apple Health never says what was granted, so the phone remembers that the question was
  asked and the row goes away after one tap. Turning the master switch on asks for the new types
  with the old ones.
- Sleep and heart data are asked for only while Wellness is on. With Wellness off, turning the
  health store on asks only for workouts and body weight; turning Wellness on later asks nothing by
  itself, and the *Allow sleep and heart data* row and card ask with one tap.
- New settings (stored with the other preferences): `wellnessScores` (default on), `readinessOnToday`
  (default on), `readinessAdjusts` (default on), `sleepGoalMinutes` (default 480).
- Release work: HealthKit usage text, Health Connect permissions in the manifest and the Play
  Console health declaration for each new type, privacy policy.

### 1.7 Sync, API and MCP

Decided 2026-12-13: wellness data may go to the server, and whether it does is the
lifter's choice. Since 2026-12-25 that choice is its own: signing in syncs the training log, health
data only once the lifter turns on *Sync health data* (*Consent* below). Without an account, or
signed out, nothing leaves the phone (`docs/SYNC_CLIENT.md`).

- **Sync.** `wellness_days` becomes one more synced collection (`docs/SYNC_AND_API.md`): `id` = the
  day, `day`, and a JSON `document`, with the common columns. Last write wins per day. A device
  writes a day only from its own health-store read and only when that read has a main sleep or at
  least one signal, so a tablet without a health store never blanks a day the phone filled; it
  receives the days through pull and shows the same scores.
- **What the document holds.** The `WellnessDay` of 1.3 (camelCase, every field optional, unknown
  keys kept by the server) and `scores`: a snapshot of what the app shows for the day, worked out by
  the writing device. The app ignores the snapshot and always recomputes; it exists so the API, the
  web and MCP can answer without the formulas living on the server twice.
- **What the snapshot says** (`domain/wellness/score_snapshot.dart`, algorithm 3; every block but
  the first line is optional, so older snapshots and older apps stay readable):
  - `{algorithm, sleep, sleepNeeded, readiness, readinessBand, bodySignalsOff}`, `checkInAt` (the
    `answeredAt` of the check-in the numbers count) and `at` (when they last changed);
  - `readinessDetails`: the parts with their points, weight, value and normal range, the warnings,
    the level and whether rest comes first (part 11), the line of advice by its name;
  - `sleepDetails`: the time asleep, the need and the band, the contributors, what is missing and why, the usual bedtime, the bank with each
    of its seven nights and how much it counts (`bankNights`, newest first), tonight's need and its parts; `strain`: the value, its scale, the target, the plan's Strain and the
    sessions; `load`: the status, the week against the usual one and six weeks;
  - `energy`, only of today: the number from each minute after waking on which it changes, so the web
    shows the app's number at any moment and works nothing out;
  - `markers`: each biomarker's value, 7-day average, normal range and mark; `normals`: the usual
    range of the two scores before the day and, in `after`, with it (what a trend that ends on the day
    shows); `age`: the biological age and its factors;
  - `heartZones`, only of today: the lowest bpm of the automatic zones 2 to 5 (`lowers`) and what they
    were worked out from (`from`: `reserve`, or `maximum` while no resting rate is known), whatever the
    lifter's own zones are. The web tells cardio targets by them where the lifter has none of their own
    (`web/src/cardio/useZoneBounds.ts`), from the latest of the last 14 days that has them. They are
    made of the resting heart rate, so they stay behind `/v1/wellness/days`: a coach never gets them.
  `bankNights` and `heartZones` came later without a new `algorithm`: the days of the last 182 are
  compared with what the app would write now and gain them at its next start; a reader takes a day
  without them as one from an older app.
  Muscle recovery is not in it: the server works it out from the log by the same shared cases
  (`fixtures/muscle-recovery.json`), so there is one number for it. The whole of a made-up day is in
  `fixtures/wellness-snapshot.json`, written by the app's test and read by the API's.
- **Who writes it, and when.** `SnapshotKeeper` (`features/wellness/snapshot/`) reads the providers
  the screens read and writes a few seconds after anything they read changed: a night, a check-in
  (also one that came from the web), a workout, the plan, the goal. It looks at the days from the
  first changed one on; at the start of the app and of a day, at the last 182, and at older stored
  days whose snapshot has a lower `algorithm` (one with a higher one is left alone). Days without
  health data get a document with the snapshot alone; it is no wellness day for the app's own lists,
  the backup or the CSV. A device writes once it has synced and only when it reads the nights itself
  or no stored day has any, so a tablet never puts poorer numbers over the phone's.
- **Consent.** These are health data (GDPR article 9), so they go up only on an explicit yes: the
  switch *Sync health data* in the account section, off until the lifter turns it on or says yes to
  the question asked once after signing in (closing it means no). The answer belongs to this device
  and this account (`sync_accounts.sends_health`, schema 36); an account that already sent wellness
  data when the app was updated keeps it on. It covers `wellness_days`, `wellness_check_ins`, the
  day's Readiness answers (`readinessPlan.<day>`) and the band and score in a workout's Readiness
  mark (`domain/sync/health_sync.dart`). While it is off they wait in the outbox and go up when it
  is turned on; deletions go up either way, and what other devices sent still comes down. Turning it
  off leaves what is in the account and says that *Delete wellness data* removes it. As everywhere,
  they never appear in logs or error reports (engineering standards §7).
- **Deleting.** *Delete wellness data* removes the days on the phone and, through sync, in the
  account. Account deletion and *Delete everything* cover the collection like any other.
- **Local export and restore** (2026-12-13: all of this data can be saved locally). It
  needs no account and no server, so it is built with the data, not with the server slice:
  - `soretoday.backup` gains `wellnessDays` (every stored day as its JSON, 1.4) and
    `wellnessCheckIns` (every check-in, 6.3). The wellness preferences of 5.3 are settings and
    travel with the rest. The backup version goes up; an older backup restores with none of the
    two, and an older app reading a newer file ignores them as it does any unknown key.
  - The *automatic* backup leaves out the days, the check-ins, the day's Readiness answers and the
    score in a workout's Readiness mark (`ExportService.snapshot(health: false)`): its folder may be
    in iCloud Drive, where App Review Guideline 5.1.3 allows no health data. For the same reason it
    has no heart rate of a cardio set (average, maximum, time in zones; an average typed by hand
    goes too, for it cannot be told from a measured one) and none of the workouts and weigh-ins
    read from the health store. Restoring it keeps what the phone has of all this
    (`app/lib/data/backup_health.dart`).
  - Restore puts the days and check-ins in inside the same transaction as everything else and,
    like the rest of a restore, merges: a day in the file overwrites the stored day of the same
    date, other days stay. Scores are not in
    the file: they are calculated from the restored days, so a restore on another phone shows the
    same numbers.
  - The CSV export gains `wellness.csv`, one row per day: the date, the night (bedtime, wake time,
    time asleep, stages, awakenings, source), the day's values (HRV and its kind, night heart
    rate, respiratory rate, SpO₂, temperature, steps, active energy, VO₂ max), the check-in
    answers, the Sleep, Readiness and Strain of that day as calculated at export (on the web: as the
    phone last wrote them), and
    `readiness_answer`, the lifter's answer to the day's Readiness offer (part 11).
  - The export screen says in one line that the file holds sleep and heart data. These are health
    data: the file is written only where the lifter sends it, and none of it is logged.
  - *Delete wellness data* and *Delete everything* leave nothing of it behind on the phone; a
    backup file the lifter saved earlier is theirs and is not touched.
- **API.** `GET /v1/wellness/days?from=&to=` (scope `read`): the days with their signals and the
  score snapshot, newest first, at most 186 days a call; `details` picks the blocks of the snapshot
  to answer with (`strain,load`, or `none`); a day the lifter answered the Readiness
  offer carries `plan: {choice, level, auto}` (part 11, §11.8). `GET /v1/wellness/tonight?day=`:
  sleep needed after that day (2.2), the debt and the bedtime for it. The rule is held to the app's
  by `fixtures/tonight.json`.
- **MCP.** `get_wellness` (read): the same for a day or a range, so a model can answer "how did I
  sleep" or "should I train hard today" from the lifter's own numbers, and, with each day's
  `plan`, "did I train lighter on Monday".

---

## Part 2: Sleep

### 2.1 Sleep score

Scored for the main sleep, against **Sleep needed** (2.2) as it stood before that night.

| Contributor | Weight | 0 points | 100 points |
|---|---|---|---|
| Time asleep | 30 % | 50 % of sleep needed | 100 % or more |
| Efficiency (asleep / in bed) | 15 % | 75 % | 95 % or more |
| Continuity | 10 % | — | 0–1 awakenings; 15 points off for each further one, never under 10 |
| Deep sleep | 12.5 % | none | the deep target or more |
| REM sleep | 12.5 % | none | 20 % of sleep needed or more |
| Heart rate dip | 10 % | 5 % | 15 % or more |
| Bedtime consistency | 10 % | 2 hours from the usual bedtime | at the usual bedtime |

Linear between the two ends. Heart rate dip = `(dayHr − nightHr) / dayHr`.

Deep target: a share of sleep needed that falls with age, 16 % up to age 30 down to 10 % from 70,
linear between (`birthYear`); 13 % when the age is not known. Sex is not asked for and not used.

Bedtime consistency: the usual bedtime is the mean of the last 7 nights' first asleep moments,
taken on the clock face (a circular mean, so 23:50 and 00:10 average to midnight); the deviation is
the shortest way round, in minutes; points `100 × (1 − deviation / 120)`, never under 0. It needs 3
of the last 7 nights.

Missing contributors drop out and the weights of the rest are scaled up to 100 %: no stages
(`hasStages` false) drops deep and REM, no `dayHr` drops the dip, fewer than 3 earlier nights drops
consistency. The detail page says what was left
out and why. Time asleep is required.

Bands: 85+ *Great*, 70–84 *Good*, 50–69 *Fair*, under 50 *Poor*.

### 2.2 Sleep needed

`needed = goal + strainExtra + debtExtra`, at most `goal + 90 min`.

- `goal`: `sleepGoalMinutes`.
- `strainExtra`: 0.25 minutes for each load point of the day (4.1), at most 45.
- `debtExtra`: a quarter of the sleep debt (2.3), at most 60. A debt is paid back over several
  nights, not in one.

Shown as *Tonight: 8 h 35 min*, with the three parts spelled out on the Sleep page.

### 2.3 Sleep bank

Over the last 7 nights, newest first, weights `1.0, 0.85, 0.7, 0.55, 0.4, 0.25, 0.1`:

`balance = Σ weight × (asleep + naps − goal)`; a night without data counts as 0.
`debt = max(0, −balance)`.

### 2.4 Worked examples (tests)

| Case | Input | Expected |
|---|---|---|
| Good night | needed 480, asleep 432, in bed 470, 2 awakenings, deep 62, REM 95, age 38, day HR 72, night HR 56, bedtime 20 min off | parts 80 / 84.6 / 85 / 87.3 / 99 / 100 / 83.3 → **87** |
| Short, broken | needed 510, asleep 330, in bed 400, 4 awakenings, deep 35, REM 55, age 38, day HR 70, night HR 62, bedtime 95 min off | parts 29.4 / 37.5 / 55 / 46.4 / 53.9 / 64.3 / 20.8 → **41** |
| No stages, no day HR, first nights | needed 480, asleep 450, in bed 480, 1 awakening | parts 87.5 / 93.8 / 100, weights rescaled → **91** |
| Logged night (2.5) | asleep 420, needed 480, quality 4, bedtime 30 min off | D 0.808, Q 0.75, C 0.75 → **78** |
| Logged, first nights | asleep 360, needed 480, quality 2, no usual bedtime yet | D 0.631, Q 0.25, C 0.8 → **57** |
| Needed after short nights | goal 480, last nights 390, 390, 390, then four at 480, day load 66 | balance −229.5, debt extra 57.4, strain extra 16.5 → **554 min** |
| Needed with a gap | goal 480, nights 360, none, 400, 420, 480, 500, 450, day load 140 | balance −207, debt extra 51.8, strain extra 35 → **567 min** |

### 2.5 A night without a wearable

When the health store has no main sleep for the night and the lifter answered the check-in (part 6)
with a bedtime and a wake time, the night is **logged**: asleep = wake − bedtime, across midnight,
held within 0 … 16 hours.

`sleep = 100 × (0.55 × D + 0.25 × Q + 0.20 × C)`, rounded, held within 1 … 100

- `D = min(1, asleep / needed) ^ 1.6`: sleeping past the need adds nothing, a short night costs
  more than its share.
- `Q = (quality − 1) / 4` from the 1–5 answer.
- `C = 1 − deviation / 120`, never under 0, as in 2.1; `0.8` with fewer than 3 of the last 7 nights.

Sleep needed (2.2) and the sleep bank (2.3) take a logged night like a measured one. The Sleep page
marks the night *Logged by you* and shows the three parts in place of the six. A measured night
always wins over a logged one for the same day.

---

## Part 3: Readiness

### 3.1 The score

Each signal becomes a `z`: how many standard deviations last night was from the lifter's normal,
signed so that positive is better.

- `zHrv = (ln hrv − mean) / sd`
- `zHr = (mean − nightHr) / sd` (a lower night heart rate is better)

`z` is held within −3 … +3 and mapped to points with one curve:

`points(z) = 100 / (1 + e^(−1.25 × (z + 0.5)))`

A night exactly at the lifter's normal gives 65, one sd better 87, one sd worse 35, two worse 13.
Normal reads as "fine", not as "half".

Four parts, each 0–100:

| Part | Weight | From |
|---|---|---|
| HRV | 0.36 | `points(zHrv)` |
| Night heart rate | 0.16 | `points(zHr)` |
| Sleep | 0.28 | the Sleep score, measured or logged |
| Body | 0.20 | the check-in (part 6): `100 × mean((rested − 1) / 4, (5 − soreness) / 4, (5 − stress) / 4)` |

`readiness = weighted mean of the parts that are there − warnings − loadPenalty`, rounded, held
within 1 … 100.

- A missing part drops out and the other weights scale up. Without a check-in that is
  `0.45 × points(zHrv) + 0.20 × points(zHr) + 0.35 × sleepScore`, the formula this part started
  with.
- **Needed: HRV with a baseline, the Body part, or night heart rate with a baseline together with
  Sleep.** Sleep alone gives a Sleep score and no Readiness. Night heart rate alone gives none
  either: with the watch off all night it is the store's resting rate of the day, not of the night,
  and as a part worth 0.16 it would stand for the whole score (it once made a morning with no
  watch and no check-in 82, High). Today then shows *Last night isn't in yet* with the check-in. So a lifter with no wearable gets a Readiness from the check-in
  (Sleep 0.28 and Body 0.20, scaled up), and a lifter whose baseline is still learning gets one
  from day one if they check in.
- `loadPenalty` applies only when neither heart part is there: 0.5 for each point of yesterday's
  Strain above 70, at most 15. With a wearable a hard day already shows in HRV and night heart
  rate and is not counted twice.
- A resting heart rate or HRV typed into the check-in is a signal of its own kind (`typed`), with
  its own baseline under 1.5; it never mixes with measured values.
- The Readiness page says what the number is built from: *From your watch and your check-in*,
  *From your watch*, *From your check-in*.
- Without HRV the page says so: *Based on heart rate and sleep. Your device does not share HRV.*

Warnings take points off only when a signal leaves the normal range the wrong way; they never add:

| Signal | Points off | At most |
|---|---|---|
| Respiratory rate above normal | `4 × (z − 1.5)` | 8 |
| Temperature above normal | `10 × (°C above mean − 0.4)` | 8 |
| SpO₂ under normal | `3 × (points under mean − 1.5)` | 6 |
| All together | | 15 |

When the warnings total 8 or more, or two of them fire while `zHr ≤ −1`, the day carries the flag
`bodySignalsOff`: *Several signals are outside your normal range. An easy day may help.*

Bands: 67+ *High*, 34–66 *Moderate*, under 34 *Low*.

### 3.2 Worked examples (tests)

Baseline in all: ln HRV mean ln 50, sd 0.18; night heart rate mean 55, sd 2.5.

| Case | Input | Expected |
|---|---|---|
| Ordinary day | HRV 52, HR 54, sleep 78 | z 0.22 / 0.40, points 71.0 / 75.5 → **74** High |
| Run down | HRV 34, HR 61, sleep 55; respiratory rate 15.9 against 14.2 ± 0.6; temperature +0.7 °C; SpO₂ 0.5 under | z −2.14 / −2.40, points 11.4 / 8.5, weighted 26.1, warnings 5.3 + 3.0 + 0 → **18** Low, `bodySignalsOff` |
| No HRV | HR 53, sleep 82 | points 83.5, weights 0.20 and 0.35 rescaled → **83** High |
| Very good | HRV 63, HR 52, sleep 90 | points 90.3 / 89.3 → **90** High |
| Ordinary day, feeling good | as the first row, check-in rested 4, soreness 2, stress 2 | body 75 → **74** High |
| Ordinary day, feeling rough | as the first row, check-in rested 2, soreness 4, stress 4 | body 25 → **64** Moderate |
| Check-in only | logged night of 2.4 (asleep 420, needed 480 after a rest day → 78), rested 4, soreness 2, stress 2 | body 75, (0.28 × 78 + 0.20 × 75) / 0.48 → **77** High |
| Check-in only, after a hard day | the same answers, yesterday's Strain 82 at scale 75: 128.6 load points add 32 min to sleep needed (2.2), so the logged night scores 74 | (0.28 × 74 + 0.20 × 75) / 0.48 = 74.42, − 6 → **68** High |
| Check-in only, rough | logged sleep 47, rested 2, soreness 4, stress 3 | body 33.3 → **41** Moderate |

### 3.3 The Today card

Readiness and soreness are the two things Today leads with.

Shown on Today when `wellnessScores` and `readinessOnToday` are on and today has a Readiness or a
Sleep score, from the health store or from the check-in. No data for last night means no number
(never yesterday's), and the Wellness tab says *No sleep data for last night*. A number the watch
already gives is shown at once: while the check-in is on and unanswered the card carries the
**Check in** button under the number (*Add how you feel*), and the number updates when the answer
comes. With no number yet, the card is the check-in card of 6.2.

**Soreness** sits with it, switch `sorenessOnToday`: the muscles the recovery model
(`domain/recovery/`) holds as recovering, most tired first, three at most (*Recovering: Chest,
Front delts, Triceps*), with the check-in's soreness answer beside them once given. A tap opens the
muscle recovery screen. It needs no wearable and no check-in.

Content, compact: the Readiness number and band; arrows for HRV and night heart rate against the
normal range; time asleep; one line from 3.4. With a Sleep score only: the Sleep number and time
asleep. A tap opens the Readiness page.

### 3.4 What Readiness changes

This is where we differ from Bevel, which gives a target number and leaves the lifter to work out
what to do. We know the plan, so the advice is about the actual session. Nothing changes by itself:
the app offers, the lifter picks (as with every other proposal in the app). `readinessAdjusts` off
means the line is information only.

| Readiness | Lifting today | Cardio today |
|---|---|---|
| High | As planned. No push to do more than the plan. | As planned |
| Moderate | As planned | As planned |
| Low | Offer three choices: **Go lighter**, **Move it** (the existing day move), **Train as planned** | Easy only (`DayAdvice.easyOnly`) |
| Low two days running, or `bodySignalsOff` | The same, with *Rest today* offered first | Easy only, rest offered first |

**Go lighter** for this workout only: one working set less on every exercise that has three or
more, and one more rep in reserve on working sets **that have a RIR target**. Sets without a RIR
target are not given one. Warm-ups, the plan and later weeks are untouched; progression reads the
session as a lighter day and does not count it as a missed target.

A generated (Smart) workout takes the band as an input: Low asks for about 20 % fewer sets. The
muscle recovery model keeps choosing *which* muscles to train; Readiness only scales *how much*.

The line on the card, by rule (first that applies): body signals off → Low with a hard session
planned → Low → load status *Overreaching* (4.3) → sleep debt over 2 hours → High after two
Moderate or Low days → none.

**Part 11** ([wellness/READINESS_PLAN.md](wellness/READINESS_PLAN.md), specified and built
2026-12-14) takes this further: a line every day, one question a day on a lower day (held weights or a
lighter session), and what an applied answer does to the weight tips, progression, cardio and the
Smart workout. Where it and this section differ, part 11 is the newer.

---

## Part 4: Strain and training load

### 4.1 Load points

One unit for lifting and cardio, from data the app already has. One point is one minute of cardio
at a moderate effort (zone 3).

- **Cardio with time in zones**: `Σ minutes in zone × zoneWeights` (`0.4, 0.6, 1.0, 1.6, 2.2`,
  already in `cardio_intensity.dart`).
- **Cardio without zones**: `minutes × CardioIntensity.weight` (from logged effort, the plan or
  neutral, as today).
- **Lifting**: 3 points for each working set, 1.5 for an easy one (RIR 4 or more), 0 for warm-ups;
  the same effort rule as the muscle recovery model.
- Workouts imported from the health store count like any other.

The muscle recovery model keeps its own unit (hard sets per muscle): it answers "is this muscle
ready", load points answer "how much did the whole day take".

Not counted in v1: movement outside workouts (steps, chores). Bevel calls that passive strain; it
needs all-day heart rate and adds little for a training app.

### 4.2 Strain

`strain = 100 × (1 − e^(−load / scale))` for the day's load points.

Each further point adds less, so two sessions do not read as twice one. The number approaches 100
and never passes it.

`scale` is personal, so a lifter's usual training day reads as 60 whatever their level:
`scale = usualDay / 0.916`, held within 40 … 150, where `usualDay` is the median load of the
training days (load above 0) of the last 42 days. With fewer than 6 training days in that time
`scale = 75`. The scale of a day is fixed when the day ends, so history does not move. Where the scale is held at 40
or 150 the usual day does not read as 60; the page then says what it does read.

**Target.** Today's Readiness band gives a range to aim for, in the same 0–100: High 55–75,
Moderate 40–60, Low up to 35. The Strain dial draws it as a band; the plan's expected Strain is
shown against it (*Plan: about 62 · in range*). Above the range it reads *above today's range*, in
amber; under it reads *under range* in plain text, with no colour and no advice, since an easy day
is never a fault. Without a Readiness there is no target.

The plan's expected Strain is computed the same way from the planned sets and cardio, and shown
before the session: *Today's plan: about 59*.

### 4.3 Training load

- `week` = load points of the last 7 days, today included.
- `usual` = load points of the last 42 days ÷ 6.
- `ratio = week / usual`.

Seven days always hold one of each weekday, so the number does not swing with the day of the week.

| Ratio | Status | Line |
|---|---|---|
| — | *Calibrating* | fewer than 8 training days in the 42, or a log younger than 28 days (then `usual` = the days there are ÷ 7); the line reads *Learning your usual week: it takes 4 weeks and 8 training days.* |
| under 0.8 | *Below usual* | less than your usual week |
| 0.8 – 1.1 | *Steady* | holding your level |
| 1.1 – 1.3 | *Building* | a little more than usual: where progress comes from |
| 1.3 – 1.5 | *Pushing* | a big week; watch your sleep and Readiness |
| over 1.5 | *Overreaching* | far above your usual week |

Each band includes its lower end. The 0.8–1.3 range follows the common reading of acute-to-chronic workload; the evidence behind
exact cut-offs is weak, so the wording stays descriptive and never predicts injury. *Pushing* or
*Overreaching* with a three-day mean Readiness under 50 adds *…and you are not recovering well*.

Lifting and cardio points are kept apart in the data, so the chart can stack them; the status is
for the two together. Sets per muscle already live in Progress (muscle volume) and are linked, not
repeated.

### 4.4 Worked examples (tests)

| Case | Input | Expected |
|---|---|---|
| Lifting and a cool-down | 16 hard and 4 easy working sets, 20 min in zone 2, scale 75 | 54 + 12 = 66 points → Strain **59** |
| Long run | minutes in zones 10 / 50 / 20 / 10 / 0, scale 75 | 70 points → Strain **61** |
| A usual day, personal scale | usual day 66 → scale 72.0; 66 points | Strain **60** |
| A big day, personal scale | usual day 66; 110 points | Strain **78** |
| An advanced lifter | usual day 130 → scale 141.9; 130 points / 180 points / 66 points | Strain **60** / **72** / **37** |
| A light trainer | usual day 30 → scale held at 40; 30 points | Strain **53** |
| New lifter's scale | 4 training days in 42 | scale **75** |
| Rest day | nothing | 0 → Strain **0** |
| Steady | six weeks of 198 points | ratio 1.00 → *Steady* |
| A bigger week | five weeks of 198, this week 257 | usual 207.8, ratio 1.24 → *Building* |
| A very big week | five weeks of 198, this week 430 | usual 236.7, ratio 1.82 → *Overreaching* |
| A week off | five weeks of 198, this week 0 | usual 165, ratio 0 → *Below usual* |
| New lifter | 3 weeks of log | *Calibrating* |

---

## Part 5: The Wellness tab and settings

### 5.1 Tabs

`Today · Workouts · Progress · Wellness · Profile`. The exercise library moves to a row in Profile
and stays reachable from every exercise picker, as now.

The tab is there whenever **Wellness** is on (5.3), wearable or not: Strain, training load and
muscle recovery need neither a watch nor a check-in. With both off it shows those three and one
card that explains what connecting adds. With **Wellness** off the bar is
`Today · Workouts · Progress · Profile`.

### 5.2 The page, top to bottom

Each card from 5 on has its switch in Profile → Wellness (5.3) and is hidden where its data is
missing.

1. **Day** with a pager to earlier days.
2. **Three dials**: Readiness, Sleep, Strain. A dial without data is drawn empty with its reason
   under it (*No sleep data for last night*, *Learning your normal: 4 of 7 nights*).
3. **One line** of advice (3.4).
4. **Check-in card** (6.2), while today's is unanswered.
5. **Energy** (part 7).
6. **Sleep**: time asleep against needed, the stage bar, *Tonight: …*.
7. **Training load**: the last 7 days against the usual week, status, stacked lifting and cardio.
8. **Muscle recovery**: a small body figure; a tap opens the existing recovery screen. It sits
   before the slow-moving numbers because it picks today's muscles.
9. **This morning's check-in** with *Change*, and the 14-day stress line.
10. **Biomarkers** (part 8): tiles, each opening its trend page.
11. **Biological age** (part 9).

Detail pages: **Readiness** (each part with its points, value and normal range; the warnings; 30-day
history), **Sleep** (contributors, stages over the night, 14 nights, sleep bank, sleep needed),
**Strain and load** (today's sessions with their points, the 6-week chart).

Every number that comes from a formula has an *i* that says in two sentences what it is made of.

### 5.3 Settings (Profile → Wellness)

Everything about wellness lives in one settings category, **Wellness**, a row in Profile that opens
its own page (2026-12-13). It takes the place of the *Health* section and holds the
integration, the check-in, what Today shows, what the Wellness tab shows, and the data. Onboarding
(10.2) guides the lifter to turn it all on; this page is where each piece is changed afterwards.

| Group | Setting | Default | Effect |
|---|---|---|---|
| | **Wellness** | off until onboarding (10.2) | The switch over everything below. Off: no card on Today, no Wellness tab (the bar shows four tabs), nothing read from the health store for wellness. Stored data stays |
| Connections | Sync with Apple Health / Health Connect | off until chosen | Writes workouts and body weight; reads sleep, heart data and workouts from other apps, as today. The row *Allow sleep and heart data* (1.6) sits under it |
| Connections | Daily check-in | off until chosen | The morning questions of part 6 |
| On Today | Readiness | on | The Readiness card, or the check-in card while it is unanswered |
| On Today | Soreness | on | The soreness line (3.3) |
| On Today | Readiness adjusts suggestions | on | Off: a Low day never offers a lighter session |
| On the Wellness tab | Readiness and Sleep scores | on | Off: no Sleep or Readiness number anywhere, Today included; Strain stays |
| On the Wellness tab | Energy | on | The Energy card (part 7) |
| On the Wellness tab | Sleep | on | The Sleep card |
| On the Wellness tab | Training load | on | The Strain dial and the load card |
| On the Wellness tab | Muscle recovery | on | The muscle recovery card |
| On the Wellness tab | Check-in and stress | on | The answers and the stress line |
| On the Wellness tab | Biomarkers | on | The tile section (part 8) |
| On the Wellness tab | Biological age | on | The card and page of part 9 |
| Sleep | Sleep goal | 8 h | Sleep needed, sleep bank |
| Data | Delete wellness data | | See below |

- Every switch is a preference: `wellnessEnabled`, `dailyCheckIn`, `readinessOnToday`,
  `sorenessOnToday`, `readinessAdjusts`, `wellnessScores`, `energyShown`, `sleepShown`,
  `trainingLoadShown`, `muscleRecoveryShown`, `checkInShown`, `biomarkersShown`,
  `biologicalAgeShown`, `sleepGoalMinutes`. (`wellnessScores`, `readinessOnToday`,
  `readinessAdjusts` and `sleepGoalMinutes` exist since slice 1; the rest are new.)
- A switch hides a card; it does not stop the calculation behind another card and deletes nothing.
  What was collected stays until *Delete wellness data*.
- A card whose data is missing is hidden whatever its switch says; its row then carries a line
  saying what it needs (*Needs a watch or the check-in*).
- The scores need the health store or the check-in, either is enough. With both off the tab shows
  Strain, training load and muscle recovery, which come from the training log.
- The health integration also writes workouts and body weight, which is not wellness. It stays one
  switch, in this category, so there is one place for Apple Health and Health Connect; with
  **Wellness** off the row is still shown and still works for writing.

*Delete wellness data* is the last row, with a confirmation: it removes every stored day and every
check-in on the phone and, when the lifter syncs, in the account.

---

## Part 6: Daily check-in

Planned 2026-12-13 from the second reference. It does two jobs: it gives a lifter with no wearable
a Sleep and a Readiness, and it adds how the body feels, which no sensor reads, for everyone.

### 6.1 What is asked

| Question | Answer | Asked |
|---|---|---|
| Soreness | 1 (none) … 5 (very sore) | always |
| Rested (*How rested do you feel?*) | 1 (drained) … 5 (fresh) | always |
| Stress | 1 (calm) … 5 (very stressed) | always |
| Bedtime and wake time | two times | only when the health store has no main sleep for the night |
| Sleep quality | 1 … 5 | with the two times |
| Resting heart rate, HRV | bpm, ms | optional, only when the store has none for the night |

The second question is not called Energy, so it is never mistaken for the Energy estimate of
part 7. Three taps for a lifter with a watch. Mood is not asked: the reference collects it and never uses
it, and we collect nothing we do not use. Weight is not asked here; the body weight log has its own
entry.

### 6.2 When and where

- One check-in per day, for the day the lifter woke up on. It can be answered and changed all day;
  a past day without one can be filled in from the Wellness day pager.
- The check-in is **a button that opens its questions** (2026-12-13). With `dailyCheckIn` on
  and today's not answered, Today shows a short card, *How do you feel this morning?*, with
  **Check in** and **Not today**. *Check in* opens a sheet with the questions, each a row of five
  numbered keys with both ends labelled; *Save* becomes active after the third answer. A lifter
  without a watch gets the bedtime, wake time and sleep quality in the same sheet. *Not today*
  dismisses it for the day.
- The Wellness tab carries the same card; a past day's button reads **Add check-in**. Once
  answered, the tab shows the answers with *Change*, which opens the same sheet.
- One notification, the check-in reminder, off by default: see `APP_FOCUS.md` decision 1 (it
  replaced *No notification in this version*, 2026-12-14).
- Checks before saving: a night under 1 hour or over 14 asks *Is that right?*; resting heart rate
  30–130 bpm, HRV 5–250 ms.

### 6.3 Storage

- Table `wellness_check_ins` (schema 29): `id` = the day, the answers as JSON, `updated_at`. Kept
  apart from `wellness_days`, which holds only what the health store said, so a late re-read of the
  store never touches an answer and each can be deleted, synced and explained on its own.
- Pure domain in `domain/wellness/`: `CheckIn`, the Body part of 3.1, the logged night of 2.5.
- It follows sync like the wellness days (1.7): one more collection in slice *Server*, the same
  consent wording, the same delete.

---

## Part 7: Stress and energy

### 7.1 Stress

Stress is the check-in's answer, nothing derived. The Wellness tab shows today's answer and its
14-day line. A stress score from daytime HRV stays out (see *Not in this version*).

### 7.2 Energy

An estimate of how much is left in the tank right now. It starts the day at Readiness and drains
with training, stress and the hours awake.

`energy = readiness − 0.45 × strainSoFar − 4 × (stress − 2, held within 0 … 3) − 2.5 × (hoursAwake − 8, never under 0)`,
rounded, held within 0 … 100.

- `hoursAwake`: from the end of the main sleep (the store's, else the check-in's wake time) to now.
  Without a wake time or without today's Readiness there is no Energy.
- Without a stress answer its term is 0.
- **By tonight**: the same formula at the usual bedtime (2.1), with the Strain of the load already
  done plus the load still planned today. Shown as a second, smaller number.
- It is a pure function of numbers the app already has and the clock; only today's snapshot carries
  it, for the web (1.7). The card
  says *Estimate*, and the *i* names the four things it is made of.

| Case | Input | Expected |
|---|---|---|
| Morning | Readiness 74, no training yet, stress 2, 3 h awake | **74** |
| After training | Readiness 74, Strain 59, stress 2, 11 h awake | 74 − 26.6 − 0 − 7.5 → **40** |
| Late evening | the same, 15 h awake | 74 − 26.6 − 17.5 → **30** |
| Stressful day | the same, stress 4 | 30 − 8 → **22** |
| By tonight, session done | Readiness 74, Strain done 60, nothing left planned, bedtime 15.8 h after waking | 74 − 27 − 19.6 → **27** |
| By tonight, before the session | Readiness 74, planned Strain 63 | 74 − 28.4 − 19.6 → **26** |
| Empty | Readiness 28, Strain 40, stress 5, 16 h awake | below 0 → **0** |

---

## Part 8: Biomarkers

The numbers under the scores, each with its own history. One section of the Wellness tab (it takes
the place of *Last night* and *Body* in 5.2) and one trend page per marker.

| Marker | From | Normal range |
|---|---|---|
| Night heart rate | 1.3, else the check-in | baseline of 1.5 |
| HRV (labelled SDNN, RMSSD or *typed*) | 1.3, else the check-in | baseline of 1.5 |
| Respiratory rate, SpO₂, temperature | 1.3 | baseline of 1.5 |
| Time asleep | 1.2 or 2.5 | marked only under 90 % of sleep needed |
| Readiness, Sleep score | parts 2 and 3 | the bands |
| Body weight | the app's own log | the goal, where set |
| VO₂ max, steps, active energy | 1.3 | none |

- **Tile**: the latest value, the 7-day average, and the mark against the normal range (the range
  of 1.5, `mean ± 1 sd`; not the reference's flat 3 % of the average, which is too tight for HRV and
  too loose for heart rate).
- **Trend page**: 7 days, 30 days, 90 days, 6 months. Above the chart: latest, average, lowest,
  highest and the number of days with a value. 7 and 30 days draw one mark a day; longer ranges one
  bar a week (the mean of that week's values, weeks counted back from the latest day) so the chart
  stays readable. The normal band is drawn as it stood on each day.
- BMI is not a marker here: it reads a muscular lifter as overweight, and the app does not ask for
  height.
- Nothing is behind a paywall (the reference locks 30 and 90 days).

---

## Part 9: Biological age

An estimate of whether the lifter's habits read as younger or older than their years. Calendar age
plus the sum of a few factors, each a number of years:

`biologicalAge = age + (sum of the factors, held within −12 … +12)`, shown to one decimal.

| Factor | Input | Years |
|---|---|---|
| Sleep | mean time asleep of the last 30 nights with data | under 7 h: `(7 − hours) × 1.2`; over 9 h: `(hours − 9) × 0.8`; otherwise −0.6 |
| Resting heart rate | mean night heart rate of the last 30 days | `(mean − 62) × 0.15`, held within −3 … +4 |
| HRV | mean of the last 30 days against `62 − 0.55 × (age − 20)` ms | `(expected − mean) × 0.06`, held within −3 … +3 |
| Activity | minutes of logged training a week, over the last 14 days | 300 or more: −2.5; 150 or more: −1.5; 75 or more: 0; under 75: +1.5 |
| Strength | days with lifting a week, over the last 14 days | 2 or more: −1.0; 1: −0.3; none: +0.5 |
| Stress | mean check-in stress of the last 30 days | 4 or more: +1.0; over 2: +0.2; 2 or under: −0.5 |

- Needs `birthYear` and at least 7 days with a sleep value. A factor without data is left out and
  the page says so; activity and strength are always there because they come from the log.
- The page lists the factors with their years, biggest first, under *What moves it*, and the number
  of days it is built from.
- Changed from the reference: **no BMI factor** (wrong for lifters, and the reference's own was
  broken), **no alcohol factor** (it needs a journal we do not have), **strength added** (the one
  habit this app knows best, and health guidance asks for two days a week).
- Known weak spot: the HRV line was written for one kind of HRV, and Apple's (SDNN) is another.
  Until we have our own numbers it is used for every kind; tune it per kind on real data.
- Not a medical number. The page says *An estimate from your sleep, heart and training habits* and
  nothing about health, illness or lifespan.

| Case | Input | Expected |
|---|---|---|
| Fit lifter | age 38; sleep 7.4 h; night heart rate 56; HRV 50; 260 min a week; lifting 4 days; stress 2.4 | −0.6 − 0.9 + 0.13 − 1.5 − 1.0 + 0.2 = −3.67 → **34.3** |
| Run down | age 45; sleep 6.2 h; night heart rate 68; HRV 31; 60 min a week; no lifting; stress 4.1 | 0.96 + 0.9 + 1.04 + 1.5 + 0.5 + 1.0 = 5.89 → **50.9** |
| No wearable, no check-in | age 30; 200 min a week; lifting 3 days | too little data → **none**, the page says what is missing |

---

## Part 10: Switches and onboarding

### 10.1 Switches

The Wellness category of 5.3. Everything in parts 2–9 can be turned off there, one by one, and the
whole of it with the switch at the top.

### 10.2 Onboarding

Onboarding guides the lifter to turn all of it on; nothing is configured here beyond that (2026-12-13). After the training questions, a short **Wellness** guide:

1. **What you get.** One screen: a Readiness and soreness on Today each morning, a lighter session
   offered on a low day, and the Wellness tab with sleep, strain, energy and trends. *Turn on
   Wellness* or *Not now*.
2. **Connect Apple Health** / **Connect Health Connect.** What is read and why, then the system
   permission sheet (1.6) and the start of the backfill. *Skip* moves on without it.
3. **Check in each morning.** Three quick questions a day, bedtime too without a watch. *Turn on* or
   *Skip*.

Finishing the guide turns `wellnessEnabled` on with every card on; the two connections are on as
chosen. The last screen says where it all lives: *Change any of this in Profile → Wellness.*

*Not now* on the first screen leaves `wellnessEnabled` off and skips the rest; Profile → Wellness
offers the same guide later.

A lifter who installed before this existed sees the guide once, offered from a card on Today
(*New: Wellness*), since with the switch off there is no Wellness tab to put it on.

### 10.3 When the numbers start

As soon as there is something to calculate, with no setup beyond the choice above: Strain, training
load, muscle recovery and the two log-based age factors from the first workout; a logged Sleep and
a Readiness from the first check-in; measured scores from the first night the store has, with the
baseline filling in over the first weeks (1.5).

---

## Part 11: Readiness → plan

In its own file: [wellness/READINESS_PLAN.md](wellness/READINESS_PLAN.md).

---

## Not in this version

- **A measured stress score and Bevel's Energy Bank** (all-day scores from dense daytime HRV).
  Part 7 has the simple versions; decide on these after we see how good the night data is.
- Passive strain, a smart alarm, bedtime reminders, cycle tracking, lab results. (The check-in
  reminder was added by `APP_FOCUS.md` decision 1.)
- From the second reference, left out (2026-12-13): nutrition and calorie targets,
  habit tracking and habit impact, the AI coach, reminders.
- BMI and a VO₂ max factor in the biological age (the second needs the lifter's sex).
- RMSSD on iOS from beat-to-beat data.
- Writing wellness days through the REST API (another source than the phone's health store).
- Strain and training load in the API and MCP: they come from the training log the server already
  has, but need the formulas of part 4 on the server; decide when the web portal needs them.

## Decisions that can change

1. **Wellness data follows sync.** It goes to the server when the lifter syncs and not otherwise;
   there is no separate switch to sync the training log but keep wellness data on the phone.
2. **The tab is called Wellness** ("Health" would read as Apple Health).
3. **The morning score is called Readiness**, the muscle map keeps "recovery".
4. **Weights and thresholds** in parts 2–4 are starting values. They live as named constants in
   `domain/wellness/` so they can be tuned without touching logic.
5. **No sex-specific sleep targets**, because the app does not ask for sex.
6. **With a wearable we keep our own Sleep and Readiness** (against the lifter's own normal) and add
   the check-in to them; the second reference's formulas are used where there is no wearable.
7. **Strain is scaled to the lifter's own usual day**, not to a level they pick.
8. **Biological age drops BMI and alcohol and adds strength days.**
9. **"Soreness on Today"** is read as the muscles the recovery model holds as recovering, with the
   check-in's soreness answer beside them.
10. **No mood question.** (*No check-in reminder* was overridden by `APP_FOCUS.md` decision 1,
    2026-12-14.)

## Build order

One slice at a time, each with its tests from the tables above:

1. **Foundation**: the new `HealthStore` reads, `NightSleep` and `WellnessDay`, the table, backfill
   and refresh, baselines, the settings and the access button.
   *Built and merged 2026-12-13.*
2. **Tab, Strain and training load**: the Wellness tab with what needs no wearable (Strain with its
   personal scale, load, muscle recovery), Exercises moved to Profile, the biomarker tiles as plain
   values, soreness on Today, the Wellness settings category with its master switch and the
   card switches, and `wellnessDays` in the backup file, restore and CSV export (1.7).
3. **Check-in and onboarding**: the table, the questions in their sheet, the card on Today and on
   the tab, the switch, the onboarding guide and its offer to lifters already installed, and
   `wellnessCheckIns` in the backup file, restore and CSV export.
4. **Sleep**: the measured score with bedtime consistency, the logged night, sleep needed, sleep
   bank, the Sleep page.
5. **Readiness**: the four parts, warnings, the load penalty, the Readiness page, the Today card,
   the Strain target, the Low-day choices.
6. **Energy and stress**: the Energy card with *By tonight*, the stress line.
7. **Biomarkers and biological age**: tiles with average and normal range, the trend pages, the
   biological age card and page.
8. **Server**: the `wellness_days` and `wellness_check_ins` migrations and sync collections, the
   sync client and its outbox triggers, the score snapshot, `GET /v1/wellness/days`, the
   MCP tool, the consent wording.

9. **Readiness → plan** (part 11): its own six slices, listed in 11.13.
   *All six built 2026-12-14.*

Mockups come before the build of each new screen: the check-in, the onboarding step, soreness on
Today, the Energy card, the biomarker tiles and the biological age page are not on the board yet.
The mockups are not part of the public copy.
