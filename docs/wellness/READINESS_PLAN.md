# Readiness → plan

*Status 2026-12-14: built in the six slices of 11.13, with D1–D10 decided as recommended. Part 11 of [docs/WELLNESS.md](../WELLNESS.md), kept in its own file because
WELLNESS.md is already long. The mockups and notes it names are not part of the public copy. Every
number below is a starting value to tune, gathered in 11.10.*

Today the Readiness card says something only on six kinds of day, and only a Low day (or body
signals off) offers anything: *Go lighter*, *Move it*, *Train as planned*, *Rest today* (§3.4).
Nothing else in the app reads Readiness: not the workout generator, not the weight tips during a
workout, not cardio. This part closes that gap:

1. a line on the card every day;
2. one question a day when Readiness suggests a change, *for that day only*;
3. what an applied change does to lifting, to cardio and to a generated workout, as exact rules on
   the code that decides each today;
4. how sure the score must be before it may change anything.

What stays as §3.4 has it: nothing changes by itself unless the lifter turns that on; the plan,
the program, later weeks and the routine are never edited; the muscle recovery model keeps
choosing *which* muscles, Readiness only *how much*.

---

## 11.1 Where it attaches today

| Thing | Decided today by | Hook for this part |
|---|---|---|
| The card's line | `readinessLineOf` (`domain/wellness/readiness_advice.dart`) | New lines after the six, 11.2 |
| The Low-day offer | `lowDayOfferOf`, `LowDayOfferNotice` (`features/wellness/readiness/low_day_offer.dart`) | Becomes the day's offer for every level, 11.3 |
| The choice | pref `readinessChoices`, entries `2026-12-15:lighter` / `:applied` (`low_day_choice.dart`) | One setting per day, 11.8 |
| Go lighter on a started workout | `lighterSessionApplierProvider` (`low_day_actions.dart`): `lighterRemovals` + `oneMoreInReservePatch`, or `lighterPlan` for a free workout | Same applier, one more level, 11.4 |
| Weight tips during a workout | `suggestSlot` → `suggestSets` (`domain/tips/weight_tips.dart`), rule tips `ruleTips`; called from `sheetTips` (`domain/workout_sheet/sheet_tips.dart`) | New input `ReadinessEase`, rule 4a, 11.4.2 |
| Progression rules | `nextRuleStep` over `ruleSessions` (`domain/progression/`) | An eased session is left out like an easy week, 11.4.3 |
| Smart workout | `generateSmartWorkout(SmartRequest)` (`domain/generator/smart_generator.dart`), built in `generate_controller.dart`; sets per lift in `_aheadSets`, time in `_fitTo`, weights by `LoadAdvisor.suggest` | `SmartRequest.readiness`, 11.6 |
| Smart cardio block | `ConditioningPlanner.plan(ConditioningRequest)`, `CardioBlockChoice` | Block made easy and short, 11.6 |
| Suggested cardio | `suggestCardio(context, easyOnly:)` (`domain/cardio/cardio_suggestion.dart`), fed by `DayAdvice.easyOnly` | `easyOnly` also on an applied Low day, 11.5 |
| Planned cardio (program day, week plan) | the slot's sets with `CardioTarget.effort` → `zoneOfEffort` | Work segments capped, main part shortened, 11.5 |
| Guided cardio | `GuidedPicker` → `buildGuidedSession(intent, modality, minutes:)` | Preselection only, 11.5 |
| The plan's expected Strain | `planTodayProvider` → `plannedLoadOf` | Counted from the plan as applied, 11.5 |

Built and unbuilt pieces of §3.4 this part depends on: *Go lighter* is built; "a Smart workout
takes the band as an input: Low asks for about 20 % fewer sets", "cardio easy only on a Low day"
and "progression reads the session as a lighter day" are **not** built (slice 5 notes). This part
specifies all three.

---

## 11.2 A line every day

Exactly one line under the card whenever there is a Readiness. The six of §3.4 keep their place and
their text; new lines 7–12 follow, so an ordinary day is never silent. The first that applies:

| # | When | Text |
|---|---|---|
| 1 | `bodySignalsOff` | Several signals are outside your normal range. An easy day may help. |
| 2 | Low, a hard session planned | Readiness is low and {name} is a hard session. |
| 3 | Low | Readiness is low today. An easy day may suit you. |
| 4 | Load *Overreaching* | A very big training week: far above your usual. |
| 5 | Sleep debt over 2 h | You are {time} short on sleep this week. |
| 6 | High after two lower days | Back to High after two lower days. |
| 7 | Moderate under 50 (*hold zone*, 11.3) | Readiness is a little low. Keeping your weights today may suit it. |
| 8 | Moderate, lifting planned | Readiness is moderate. {name} as planned. |
| 9 | Moderate, only cardio planned | Readiness is moderate. Your cardio as planned. |
| 10 | Moderate, nothing planned | Readiness is moderate. A normal day. |
| 11 | High, something planned | Readiness is high. A good day for {name}. |
| 12 | High, nothing planned or a rest day | Readiness is high. Enjoy the day. |

- `{name}` is the first session still planned today (`PlanToday.liftingName`, else the cardio
  item's title). Line 11 with only cardio planned names the cardio.
- Once the lifter has answered the day's offer (11.3), the answer replaces the line, as it does for
  the Low day today: *{name} is lighter today.*, *{name}: same weights as last time, today only.*,
  *{name} moved to tomorrow.*, *Resting today. {name} stays in your plan.*, *{cardio} is easier
  today.* *Train as planned* brings the band's line back.
- With the check-in unanswered the card keeps *Check in* where the line goes (built that way, §3.3);
  the line appears once the answer is in.
- `readinessAdjusts` off: lines 1–12 still show (they are information), no offer, nothing applied.
- Wording rules as everywhere in Wellness: no illness, no doctor, no "you must".

Code: `ReadinessLine` gains `moderateHold`, `moderate`, `moderateCardio`, `moderateFree`,
`high`, `highFree`; `readinessLineOf` gains `hasCardioPlanned` and `holdZone` (from 11.3) and
returns non-null whenever a Readiness exists.

---

## 11.3 The day's offer

### Levels

One **level** a day, from the band, the score and how sure the score is (11.7):

| Level | Code | Offered when |
|---|---|---|
| As planned | `asPlanned` | High; Moderate 50–66. Nothing to ask: no offer, line 8–12 |
| Keep weights | `hold` | Moderate under 50 (`holdBelow`) |
| Lighter | `lighter` | Low, or `bodySignalsOff` at any band |
| Lighter, rest first | `lighter` + `restFirst` | Low two days running, or `bodySignalsOff` (as today) |

**Why not ask on every Moderate day.** Moderate is 34–66 and a night exactly at the lifter's normal
with an average Sleep score lands around 65 (3.1). Asking "hold your weights?" on every such
morning would nag most days and, if accepted, stall progression for weeks. The proposed direction
("Moderate = hold weights") is therefore narrowed to the lower half: a **hold zone** of 34–49.
Above 50 Moderate is an ordinary day.

**Why no offer on a High day.** High means *train as planned*; the progression rules already add
weight when it was earned (11.4). A High morning does not prove the lifter can do more than the
plan, and a score is noisy: an extra step taken on a noisy High and missed later counts as a miss
toward a reset. See decision D2 for the alternative.

### When it appears

On Today inside the planned session (where the Low offer sits now, `LowDayOfferNotice`), when all
hold:

- `wellnessEnabled`, `wellnessScores` and `readinessAdjusts` on;
- today has a Readiness of a confidence that allows the level (11.7);
- something is still planned today: lifting (as now) **or cardio** (new: a cardio-only Low day gets
  *Easier cardio today?*);
- the day's level is `hold` or `lighter`;
- the lifter has not answered today, and no workout of today has started.

A Smart workout's screen shows the same offer above its exercises when it is opened before the
answer (11.6). It is one answer for the day, wherever it was given.

### The choices and texts

| Level | Title | Body | Buttons, first is the main one |
|---|---|---|---|
| `hold` | Keep your weights today? | Same weights as last time on every lift. Sets, reps and cardio as planned. Just for today. | **Keep weights** · Train as planned |
| `lighter`, lifting | Lighter today? | One set fewer on each exercise with three or more, one more rep in reserve where the plan sets RIR, no added weight, and easier cardio. Just for today. | **Go lighter** · Move it · Train as planned |
| `lighter`, rest first | Easier today? | Rest today, or keep the session and make it lighter. Your plan stays as it is. | **Rest today** · Go lighter · Move it · Train as planned |
| `lighter`, cardio only | Easier cardio today? | {name} at an easy pace (zone 2) and about a quarter shorter. Just for today. | **Make it easier** · Move it · As planned |

The Low offer is **extended, not replaced**: its buttons, *Move it* and *Rest today* stay exactly as
built, *Go lighter* now also holds weights and eases cardio (11.4, 11.5). One offer component
serves every level, because the levels are steps of one scale and a lifter should meet the same
place, words and undo each time. A separate "Apply?" card for Moderate beside the Low offer would
put two ways of saying "easier today" on the screen.

Notices after a tap (with *Undo*, `Notices.of`): *Push A made lighter for today* (built), *Push A:
weights kept for today*, *Cardio made easier for today*. *Train as planned* has no notice.

### For that day only, and undo

- The answer belongs to the calendar day (`wellnessTodayProvider`). The next morning asks again from
  that morning's Readiness. Nothing is written to the program, the routine, `slot_changes` or the
  week plan.
- Before a workout starts: the card's line shows the answer with **Change**, which brings the offer
  back. The notice's *Undo* does the same.
- After the workout started: the workout screen shows a banner (11.4.2) with **Undo**, which takes
  the level off this workout: removed sets come back, the RIR patch and the held weights go, the
  tips recompute. Sets already logged stay as logged. The day's answer becomes *Train as planned*.
- When the score changes after the answer (the watch syncs late, the check-in changes): the answer
  stands. Only a move to a **stronger** level (`hold` → `lighter`, or body signals off) brings the
  offer back, with the stronger level; a milder score never takes an answer back.
- When a workout has started, nothing about that workout changes any more, whatever the score does.

### Applying on its own

Setting **Apply changes**: *Ask each day* (default) or *On its own*. On its own, the level is applied
when the day's first workout starts, with the notice *Push A: Readiness 28, made lighter · Undo*.
Allowed only at confidence *full* (11.7); at any other confidence the offer asks even with *On its
own*. *Move it* and *Rest today* are never automatic.

---

## 11.4 Lifting

### 11.4.1 What each level does to a fixed plan (program day, routine, free workout)

| | `asPlanned` | `hold` | `lighter` |
|---|---|---|---|
| Working sets | as planned | as planned | one fewer on each lift with 3 or more (`lighterFromSets`, built) |
| RIR where a target exists | as planned | as planned | +1 (`oneMoreInReservePatch`, built) |
| RIR where none exists | none is added | none is added | none is added |
| Suggested weight, rule wants **more** (`up`, `doubleUp`, `repsUp`, `timeUp`, history increase) | as the rule says | **held**: last time's weight (reps, time) | **held** |
| Rule `climb` (same weight, one more rep) | as the rule says | as the rule says | last time's reps |
| Rule `hold`, `reset`, history decrease | as the rule says | as the rule says | as the rule says |
| Set **without** a RIR target | as planned | as planned | weight to 95 % (`lowLoadShare`), see below |
| Warm-ups | from the first working weight, as now | from the held weight | from the eased weight |
| Cardio slot in the day | as planned | as planned | 11.5 |

- **A lighter set without a RIR target.** Such a set has nothing to add a rep in reserve to, so the
  weight carries the easing instead: the tip is the grid weight nearest to 95 % of the held weight
  (last time's), never above it. When that is the held weight itself, or the next grid weight down
  is under 90 % (`lowLoadFloor`), the weight is held. 100 kg → 95 kg; 60 kg → 57.5 kg; a 20 kg
  dumbbell on 2.5 kg steps stays 20 kg. Reps as planned. The app counts one rep in reserve as about
  2.5 % of the weight (tips rule 6), so 95 % is roughly two reps easier. That is a little more than
  the +1 RIR of sets with a target, on purpose: a lift with fewer than three sets keeps all of them,
  so for many isolation lifts the weight is the only easing.
- **Weights never drop on a `hold` day**, and on a `lighter` day only for sets without a RIR target.
  A day off the plan's numbers is meant to feel easier, not to restart the climb.
- Deload (tips rule 3) and an intro or deload week win over all of this: they are already lighter.
- After a break (tips rule 4) the increase is already held; `lighter` adds only its own parts.
- Bodyweight and band exercises: `hold` and `lighter` hold reps (rule `repsUp` held); sets and RIR as
  the table.

### 11.4.2 During the workout

`suggestSets` gains `ReadinessEase ease` (`none`, `hold`, `lighter`), passed in by `sheetTips` from
the workout's mark (11.8). New rule **4a**, after rule 4 and before rule 5:

- **4a. Readiness.** With `hold` or `lighter`, a history tip (rule 7) or a rule tip (rule 10) that
  would raise the weight, reps or time is the last time's instead, reason `readinessHold`. With
  `lighter`, a working set without a target RIR gets the eased weight of 11.4.1, reason
  `readinessLighter`. What the lifter does today (rule 6) still counts **on a `hold` day**: a set
  far over its range still earns *go heavier*, as after a break, because the body has just shown
  more than the morning score. On a `lighter` day rule 6 may keep or lower a weight, never raise it
  (`sessionIncrease` and `sessionTopHit` become *aim higher* at the same weight).

Tip reasons (small text under the weight, as *back from a break* now): *kept for Readiness*,
*lighter today*.

A banner at the top of the workout, the place of the deload and break banners:

- `hold`: *Readiness 48 · same weights as last time today.* **Undo**
- `lighter`: *Readiness 28 · lighter today: one set fewer, no added weight.* **Undo**

The watch's weight wheel walks the same grid and shows the same tip, so it follows without work of
its own.

### 11.4.3 Progression afterwards

- A workout done at `lighter` is left out of what the rules judge, exactly as an intro or deload
  week is (`ruleSessions` drops it): neither a hit nor a miss. The next session continues from the
  last ordinary one. This is the "progression reads the session as a lighter day" of §3.4, not built
  today: **today a Go-lighter session can count as a miss** (one more rep in reserve means fewer
  reps), and three of them in a row reset the weight by 10 %.
- A workout done at `hold` is judged normally. The held weight is one the lifter already reached,
  so a miss there is a real miss; a hit makes the rule ask for the same increase next time.
- History tips (rule 1, "last time") skip `lighter` sessions for the same reason they skip deload
  sets.

### 11.4.4 Worked examples (tests)

| Case | Input | Expected |
|---|---|---|
| Hold, double progression | 80 kg × 10, 10, 10 in 8–10, rule `up` → 82.5 × 8; `hold` | tip 80 kg, reps 8–10, reason `readinessHold` |
| Hold, climb kept | 80 kg × 9, 9, 8 in 8–10, rule `climb` → 80 × 9+; `hold` | 80 kg, 9 reps aim (as the rule) |
| Lighter, linear with RIR | 100 kg 3 × 5 reached, rule `up` → 102.5; plan 3 × 5 RIR 2; `lighter` | 2 sets, RIR 3, 100 kg |
| Lighter, no RIR target | 100 kg 3 × 8 reached, history increase → 105; plan 3 × 8; `lighter` | 2 sets, 95 kg, reason `readinessLighter` |
| Lighter, small load | 20 kg curl, history increase → 22.5, 2.5 kg steps; `lighter` | 20 kg (17.5 is under 90 %) |
| Hold, today's sets count | `hold`, first set 80 kg × 13 in 8–10 | next set's tip from rule 6: heavier |
| Lighter, today's sets do not raise | `lighter`, first set 95 kg × 12 in 8–10 | next set 95 kg, *aim higher* |
| Deload wins | deload week, RIR 3; `lighter` | deload tips only |
| Progression skips a lighter session | 100 × 5 reached; then a `lighter` session 100 × 4, 4 at RIR 3 | next ordinary day: rule `up` → 102.5, misses 0 |
| Progression counts a held session | linear, 100 kg 3 × 5 reached → `up`; a `hold` session at 100 kg: 5, 5, 4 | next day: `hold` at 100 kg, misses 1 of 3 |

---

## 11.5 Cardio

| | `asPlanned` | `hold` | `lighter` |
|---|---|---|---|
| Suggested cardio (`suggestCardio`) | as now | as now | `easyOnly: true`: a hard or long session becomes easy, `max(15, 66 % of the usual minutes)` (built path, reason *easy after today* gets a Readiness twin, `easyForReadiness`) |
| Planned cardio (program day, week-plan item, a block after lifting) | as planned | as planned | every work segment's effort capped at 5 (zone 2); intervals become one steady part of the same main time; the **main part** shortened to 75 % (`lowCardioShare`), whole minutes, the session at least 15 min (or as planned when shorter); warm-up and cool-down stay |
| Guided session started that day | as picked | as picked | the picker opens on *Fat burn* (zone 2) and 75 % of the last picked duration; *Tempo* and *Intervals* stay selectable with the note *Readiness is low today* |
| Recovery walk, run/walk step | as planned | as planned | as planned (already easy) |

- **Zone 2, not "one zone lower".** One zone lower turns intervals in zones 4–5 into zones 3–4,
  which is still hard work on a morning the body says is short of recovery. The app already has one
  answer for "easy only" (`DayAdvice.easyOnly`, `SuggestionReason.easyAfterToday`), so a Low day uses
  the same: zone 2. A session already in zone 2 only gets shorter.
- **Moderate keeps cardio as planned.** A hold day is about not adding load to the lifts; easy and
  moderate cardio does not need holding, and hard cardio on a hold-zone day is the lifter's call.
- **The guided picker only preselects.** A guided session is an explicit choice made on the spot;
  the app does not overrule it.
- **The plan's expected Strain** (`PlanToday.load`, the Strain dial's plan notch, the *Plan: about N*
  line) counts the plan **as applied**: fewer sets, eased cardio. Today it counts the full plan until
  the workout starts (slice 5 notes); this part fixes it by computing `plannedLoadOf` over the
  applied plan.

Worked examples (tests):

| Case | Input | Expected |
|---|---|---|
| Tempo, lighter | 40 min: warm-up 8, tempo 28 at effort 7, cool-down 4 | 8 + 21 at effort 5 + 4 = 33 min |
| Intervals, lighter | 30 min: warm-up 5, 5 × (3 min effort 9 + 2 min effort 3), cool-down 0 | 5 + 19 steady at effort 5 (75 % of 25) = 24 min |
| Short easy, lighter | 18 min zone 2 | 15 min (the floor), effort unchanged |
| Already short | 12 min zone 2 | 12 min (shorter than the floor: as planned) |
| Suggested long run, lighter | usual 45 min, long run due | easy 30 min, reason `easyForReadiness` |
| Hold | any planned cardio | unchanged |

---

## 11.6 A generated workout

Both ways to a Smart workout go through `generateSmartWorkout`: a Smart session the lifter opens
from Today or Workouts (**smart generation alone**), and a week-plan day whose strength source is
`smart` (`StrengthSource.smart`, **a smart program**: the planner put a Smart day there and the
generator fills it on the day). Program days and routines (**a fixed program**) are not generated
and follow 11.4.1. The rules below apply to both Smart paths identically.

`SmartRequest` gains `ReadinessAdjustment readiness` (`none`, `hold`, `lighter`), built by
`generate_controller.dart` from the day's answer (11.3). It is part of the controller's cache key, so
an answer regenerates the preview.

| | `hold` | `lighter` |
|---|---|---|
| Which muscles | unchanged (recovery model and plans ahead decide) | unchanged |
| Which exercises | unchanged | unchanged |
| Working sets | unchanged | total working sets × 0.8 (`smartLowSetShare`), rounded, taken off one set at a time: small lifts before big ones, the lift with the most sets first, a tie to the **later** lift (the generator's `_toTrim` order, except that its ties go to the earlier lift, which would cut the leading lift twice), never under 2 a lift (`smartMinSets`) |
| RIR | unchanged | +1 on working sets when the profile prescribes RIR (`prescribeRir`) |
| Weights (`LoadAdvisor.suggest`) | a progression step that raises the weight gives last time's weight | the same; without RIR targets 95 % as 11.4.1 |
| Time freed | — | not refilled: the session is shorter (the set cut runs after `generateWorkout`, beside `_aheadSets`, so no extra lift is added for the time) |
| Cardio block (`ConditioningPlanner`) | unchanged | a finisher or zone 2 block becomes zone 2 of at most 10 min (`smartLowBlockMinutes`); a warm-up block stays; *none* stays none |
| Shown | a line in the *Coming up* card: *Readiness 48: same weights as last time* | *Readiness 28: fewer sets, no added weight, easy cardio* |

- **Why the exercises stay.** Swapping to "easier" exercises on a bad morning breaks the history the
  weights are suggested from, and the next ordinary day would meet unfamiliar numbers. Fewer sets
  and no added weight are enough. See decision D7.
- **The same answer everywhere.** The Smart screen shows the day's offer when there is none yet,
  and *Change* beside the line when there is one; changing it there changes the day's answer.
- The Smart workout carries the level into the started workout (11.8), so the tips and progression
  rules of 11.4 apply to it as to any other.

### With the plans ahead and the muscle recovery model

Three things can already make a Smart day smaller: the muscle recovery model (fresh muscles chosen
first), the plans ahead (`AheadAdjustment`: a part spared, a race taper, *a little more* before a
rest day) and now Readiness. The rules that keep them from contradicting or double-counting:

1. **Different questions.** Recovery answers *which muscles* (per muscle, from the log). Readiness
   answers *how much today* (whole body, from the night and the check-in). Readiness never changes a
   muscle's freshness and the recovery model never moves the score.
2. **Cuts do not multiply.** A lift that both the plans ahead and Readiness would cut gets the
   **smaller** of the two set counts, not both cuts one after the other. A race taper keeps its own
   floor of one set; otherwise a lift keeps at least two.
3. **Readiness `lighter` cancels *a little more*.** `AheadAdjustment.harder` (one more set on the
   first two lifts before a rest day) does not apply on a `lighter` day; it still applies on a `hold`
   day.
4. **Soreness is counted once.** The check-in's soreness is a third of the Body part (3.1), and the
   recovery model already keeps sore muscles out of the session. So soreness alone never makes a
   day `lighter`: when the score worked out again with the soreness answer at 3 (`neutralSoreness`)
   would not be Low, the level is `hold`. The sore muscles are spared by the recovery model; the
   rest of the body is not cut for them. This holds for every source, the watch too.
5. **Cardio decisions take the easier.** When the plans ahead ask for *no cardio block* and Readiness
   asks for an easy short one, there is no block. When they ask for an easy zone 2 block, it is at
   most 10 min.

Worked examples (tests):

| Case | Input | Expected |
|---|---|---|
| Lighter cut | lifts with 4, 3, 3, 3, 2 working sets, the last two small; `lighter` | 15 × 0.8 = 12: the small 3 → 2, then 4 → 3, then the later big 3 → 2: **3, 3, 2, 2, 2** |
| Never under two | 2, 2, 2; `lighter` | 2, 2, 2 |
| Ahead and Readiness | legs spared (4 → 3) and `lighter` (4 → 3) on the same lift | 3, not 2 |
| Rest tomorrow and Low | `harder` and `lighter` | no extra set; the Low cut |
| Rest tomorrow and hold | `harder` and `hold` | one more set on the first two lifts, weights held |
| Block on a Low day | finisher 15 min | zone 2, 10 min |
| Low from soreness | check-in only: logged sleep 38, rested 2, soreness 5, stress 3 → Body 25, score **33** Low; with soreness 3 Body 41.7, score 40 | level `hold`, line 3 stays |
| Low from the night | check-in only: logged sleep 25, rested 2, soreness 3, stress 3 → Body 41.7, score **32** Low | level `lighter` |
| Not refilled | 55 min session, `lighter` | estimate under 55 min, no lift added |

---

## 11.7 How sure the score must be

A Readiness exists from the first check-in, or from the first night with a heart baseline (7
nights). It is much less sure in its first weeks. Four states, from the existing data (`Readiness.
learning`, `Readiness.source`, `Readiness.hasHeart`, `BaselineState`):

| State | When | Line | Offer `hold`, `lighter` | Apply on its own | Move it, Rest today |
|---|---|---|---|---|---|
| **No score** | no Readiness (Sleep only, or nothing) | none (the Sleep card says what is missing) | no | no | no |
| **Check-in only** | Readiness without a heart part (`source == checkIn`) | yes | yes; soreness counted once (11.6 rule 4) | no: always asks | yes |
| **Learning** | a heart part whose baseline is learning (7–20 nights, `learning`), or a heart part without HRV and without Sleep | yes, the card says *Learning your normal* | yes | no: always asks | yes |
| **Full** | a heart part with a ready baseline (21+ nights) and HRV or Sleep among the parts | yes | yes | yes, when chosen | yes |

- **Check-in only may still ask for `lighter`.** It is the lifter's own answer about how they feel;
  rating one's readiness is the oldest way of autoregulating training. What it may not do is act on
  its own.
- **A learning baseline may ask.** Its `sd` is held at the learning floor (1.5), so a Low there is
  already a large deviation. It may not act on its own: the lifter sees *Learning your normal* and
  decides.
- **Nothing in this part ever raises the load**, so a wrong High costs nothing. A wrong Low costs one
  lighter day the lifter agreed to.
- The offer's body adds one sentence when the state is not *Full*: *Your normal is still being
  learned* (learning) or *From your check-in* (check-in only).

---

## 11.8 What is stored

**The day's answer** replaces the `readinessChoices` list with one setting per day:
`readinessPlan.2026-12-15` = `{ "level": "lighter", "choice": "lighter", "band": "low", "score":
28, "confidence": "full", "auto": false, "at": "2026-12-15T07:42:00Z" }`.

- `choice`: `hold`, `lighter`, `asPlanned`, `move`, `rest`. `level` is what was offered. `band` and
  `score` are the morning's, so history can show what the answer was based on.
- One settings row per day, like `exercisePreference.<id>`: two devices answering on different days
  never overwrite each other through sync; the same day is last write wins. Rows older than 31 days
  are deleted (`skippedDaysKept`, built). The first start of the new version reads the old list once
  and writes its days as rows.
- *Delete wellness data* deletes these rows too: the score and band in them are health data.
- The web portal answers through the server (`GET /v1/wellness/readiness`,
  `PUT /v1/wellness/readiness/answer`), which writes the same row and starts workouts by the same
  rules (`fixtures/readiness-offer.json`, `fixtures/readiness-apply.json`). The scores themselves
  are never worked out there: the offer is about the last ones the phone sent.
- **One workout a day, on any device.** An answer is used up by the first workout that starts after
  it. A device that finds a workout of today already carrying a mark does not ease the next one,
  whichever device made that mark. The answer keeps the id of the workout that took it
  (`appliedTo`): thrown away, that workout gives the answer back to the day's next one, though not to
  one with sets logged already. An answer given while a workout runs waits for the next one, and
  a workout with nothing planned to ease does not use the answer up.

**The workout's mark**: a started workout carries `readiness`: `{ "level": "lighter", "band":
"low", "score": 28, "removed": { "<slotId>": [3] }, "patched": ["<slotId>"] }`. It is what the tips
(11.4.2), the progression rules (11.4.3) and *Undo* after the start read. It travels with the
workout: new nullable column `readiness` (JSON) on `workouts` in Drift, the server migration and the
sync contract; old apps send `null`, the server keeps the column.

**Covered by:**

| | Day's answer | Workout's mark |
|---|---|---|
| Sync | yes, as settings rows | yes, with the workout |
| Local backup and restore | yes, settings travel whole | yes, the workout |
| CSV export | `wellness.csv` gains `readiness_answer` (choice) | `workouts.csv` gains `readiness` (level) |
| `GET /v1/wellness/days` and MCP `get_wellness` | yes: each day gains `plan: {choice, level, auto}` read from the row (D8; `auto` added in slice 6); MCP names them `choice`, `offered`, `applied_by_app` | no; the workout read endpoints return it with the workout |
| Logs and error reports | never (health data, standards §7) | never |

---

## 11.9 Settings and onboarding

Profile → Wellness gains a group **Training** between *On Today* and *On the Wellness tab*. The
existing row moves into it and is reworded; nothing else moves.

| Group | Setting | Default | Effect |
|---|---|---|---|
| Training | **Readiness adjusts your training** (`readinessAdjusts`, exists) | on | Off: lines only. No offer, nothing applied, the generator, tips and cardio ignore Readiness |
| Training | **Apply changes** (`readinessApplies`: `ask` / `auto`) | Ask each day | *On its own* applies the day's level when the first workout starts, at confidence *Full* only (11.3). Dimmed while the row above is off |

Helper lines: *Offers held weights or a lighter session on a lower day* under the first row;
*Ask each day* / *On its own once your normal is learned* as the value of the second, which opens a
sheet with the two choices and one sentence each.

The onboarding guide's first screen (10.2, *What you get*) changes one bullet: *A lighter session
offered on a low day* becomes **"On a lower day, Today offers held weights, a lighter session or
easier cardio. You choose, and it lasts that day only."** No new screen.

---

## 11.10 Tunable values

In `domain/wellness/readiness_plan_rules.dart`, beside `ReadinessRules`, every rule reads them from
there:

| Name | Value | Meaning |
|---|---|---|
| `holdBelow` | 50 | Moderate under this is the hold zone |
| `lighterFromSets` | 3 | (exists in `ReadinessRules`) one set fewer from this many |
| `lighterRirAdd` | 1 | RIR added where a target exists |
| `lowLoadShare` | 0.95 | Weight of a lighter set without a RIR target |
| `lowLoadFloor` | 0.90 | Lowest share the grid may round to; under it the weight is held |
| `lowCardioShare` | 0.75 | Main part of planned cardio on a lighter day |
| `lowCardioMinMinutes` | 15 | A lighter cardio session is at least this long (or as planned) |
| `lowCardioEffortCap` | 5 | Effort cap of work segments (zone 2) |
| `easyOnlyShare` | 0.66 | (exists in `suggestCardio`) suggested easy minutes |
| `smartLowSetShare` | 0.8 | Total working sets of a Smart workout on a lighter day |
| `smartMinSets` | 2 | (exists) a lift keeps at least this many |
| `smartLowBlockMinutes` | 10 | Longest cardio block of a Smart workout on a lighter day |
| `neutralSoreness` | 3 | The soreness answer a score is worked out again with, to tell a sore day from a tired one (11.6 rule 4) |
| `planDaysKept` | 31 | (exists as `skippedDaysKept`) days of answers kept |

---

## 11.11 Decisions

| # | Question | Options | Recommendation |
|---|---|---|---|
| D1 | Ask on every Moderate day? | every Moderate / only under 50 / never | **Only under 50** (11.3): every Moderate would ask most mornings and stall progression |
| D2 | May a High day add a step? | no / one weight step / one extra set on Smart | **No, in this version.** The rules already add weight when earned; a noisy High that turns into a missed step counts toward a reset. Look again after a month of real scores; if yes, only at confidence *Full*, only on Smart, as the existing `harder` (+1 set on the first two lifts), never extra weight |
| D3 | Low cardio: one zone lower, or zone 2? | one lower / zone 2 / shorter only | **Zone 2 and a quarter shorter** (11.5): one lower keeps intervals hard |
| D4 | Ask each day, or apply on its own by default? | ask / on its own | **Ask** by default; *On its own* as a setting, only with a learned normal |
| D5 | Sets without a RIR target on a Low day | nothing / 95 % weight / one rep less | **95 % weight** (11.4.1): RIR is not on every set, and without it Go lighter would only take a set off lifts with three or more |
| D6 | May a check-in-only Readiness change the plan? | no / ask only / like a watch | **Ask only**, with soreness counted once (11.6 rule 4) |
| D7 | Should a Low Smart workout pick easier exercises? | no / machines and cables first | **No**: it breaks the history the weights come from |
| D8 | Does `get_wellness` say what the lifter chose? | yes / no | **Yes**, `plan: {choice, level}`: a model asked "did I train lighter on Monday" needs it, and it is the lifter's own data |
| D9 | Offer on a cardio-only day? | lifting only (as now) / cardio too | **Cardio too** (11.3) |
| D10 | Where do the switches live? | *On Today* (as now) / a new group *Training* | **Training**: they change training, not what Today shows |

Settled by this part and open to change like the others: the Low offer is extended, not replaced;
weights never drop on a hold day; a `lighter` workout is left out of progression; a `hold` workout
is not.

---

## 11.12 What makes this harder than it looks

- **A workout does not know it was made lighter.** `Workout` has no field for it; *Go lighter* only
  removes sets and patches RIR. So progression cannot leave the session out, and today it may count
  as a miss. Needs the `workouts.readiness` column: a Drift schema bump, a server migration, the sync
  contract, the API's workout shape, and a backfill rule for old rows (`null` = ordinary).
- **Undo after the start is not built.** The applier writes removed sets and slot patches through
  two repositories and keeps no record of what it changed; the mark of 11.8 has to store the removed
  indexes and patched slots so *Undo* can put them back.
- **The applier lives at the app root** (`lighterSessionApplierProvider`) and listens to the open
  workout; adding `hold` and cardio easing there keeps one place, but the free-workout path rewrites
  the whole plan (`setPlan`) while the program path patches: both need the cardio rule.
- **Tips take no readiness input.** `suggestSets` is pure and threaded through `sheetTips`; adding
  `ease` is simple, but every caller (workout screen, the sheet's summary, the watch bridge if it
  computes its own) must pass it, or a screen shows unheld weights.
- **The generator refills freed time.** `generateWorkout` adds lifts until the time is used and
  `_fitTo` only trims, so the Low cut must run after it (beside `_aheadSets`), and the cache key of
  `generate_controller.dart` must include the answer, or the preview keeps the old workout.
- **`AheadAdjustment.taper` is the race taper.** Reusing it for Readiness would mix the two reasons
  in the *Coming up* card and in `tapered()`; a separate `ReadinessAdjustment` merged by "smaller
  count wins" is cleaner.
- **Easy-only cardio is decided in `domain/today/day_advice.dart`** from today's done cardio only;
  the Low day has to reach it without `domain/today` reading Flutter providers: the band goes in as
  an argument from the providers that build `DayAdvice`.
- **The answer is keyed by the lifter's day** (`wellnessTodayProvider`); a workout started after
  midnight belongs to the day it started, as `lighterSessionApplierProvider` checks today.
- **`readinessChoices` is one settings row** synced last-write-wins as a whole list; two devices
  answering on different days can drop an answer. Hence one row per day (11.8).

---

## 11.13 Build slices

Each with the tests that hold its rules; all domain tests are pure Dart under `app/test/domain/`.

1. **Lines and levels** (domain only). `ReadinessLine` lines 7–12; `readinessPlanOf(readiness,
   before, plan, confidence, settings)` → level, `restFirst`, offered or not; `ReadinessPlanRules`.
   Tests: `readiness_lines_test.dart` (one per line 1–12, the order, the answered lines),
   `readiness_level_test.dart` (bands, `holdBelow` edges 49/50, body signals at High, two Low days),
   `readiness_confidence_test.dart` (the four states of 11.7, HR-only is learning),
   `soreness_counted_once_test.dart` (11.6 rule 4).
2. **The answer and the offer** (data + UI). Settings row per day with the one-time move from
   `readinessChoices`; the offer for `hold` and the cardio-only Low; *Change*; the settings group
   *Training* with *Apply changes*; the guide bullet. Tests: `readiness_plan_store_test.dart`
   (row per day, 31 days, migration, delete wellness data), widget tests `readiness_offer_test.dart`
   (each level's title and buttons, undo, stronger level re-offers, milder does not, started
   workout locks), `wellness_settings_training_test.dart`.
3. **The workout's mark, tips and progression.** `workouts.readiness` (Drift, migration, sync,
   API); the applier writes it and applies `hold`; *Undo* after start; `suggestSets(ease:)` with
   rule 4a; `ruleSessions` and history tips skip `lighter`. Tests: `readiness_tips_test.dart` (the
   eight tip rows of 11.4.4), `rule_sessions_readiness_test.dart` (the two progression rows), a
   regression test for today's bug: *a Go-lighter session is not a miss*, `workout_readiness_sync_test`
   (round trip, old row `null`).
4. **Cardio.** `easyOnly` on a `lighter` day, `easedCardio(segments)`, the guided preselection, the
   plan's expected Strain from the applied plan. Tests: `eased_cardio_test.dart` (the six rows of
   11.5), `day_advice_readiness_test.dart`, `plan_today_applied_test.dart`.
5. **Smart.** `SmartRequest.readiness`, the cut after generation, smaller-count-wins with the plans
   ahead, `harder` cancelled, the block, the *Coming up* line and the offer on the Smart screen.
   Tests: `smart_readiness_test.dart` (the eight rows of 11.6), `generate_controller_readiness_test`
   (cache key, answer from the Smart screen is the day's answer).
6. **Server and MCP.** `plan` on each day of `GET /v1/wellness/days` and `get_wellness`, read from
   the day's settings row; the CSV columns. Tests: API contract test with and without a row, MCP tool
   test.

Order matters in one place: the `hold` offer must not reach lifters before slice 3, or it promises
held weights that the tips do not show. Slice 2 therefore ships the lines, the answer store, the
settings and the cardio-only Low offer; slice 3 switches the `hold` offer on.
