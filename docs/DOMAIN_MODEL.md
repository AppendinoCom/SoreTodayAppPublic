# Domain model

The code is `app/lib/domain/`: plain Dart, no Flutter, no I/O. The API has the same rules in
`api/src/engine/`; shared cases in `fixtures/` keep the two alike.

The atoms are the **routine** and the **workout**. A program is an optional layer over routines, so a
lifter can log freely, follow single routines or a plan of many weeks.

| Layer | What is in it |
|---|---|
| Library | `Exercise`: muscles, equipment, video, note, substitutes, steps; from the bundled library, from a program or the lifter's own |
| Routine | `Routine` → `Slot` → `PlannedSet` |
| Program | `Program`: days (`Routine`) and `ProgramWeek`, what a week changes |
| Run | which cycle, week and day is next, `SlotChange` ("from now on"), `SkippedDay` |
| Workout | `Workout` → `WorkoutExercise` → `LoggedSet` |
| Gym | `Gym`: equipment and the weights it has |
| Computed, never stored | recovery of the muscles, estimated maxima, the next step of a progression, generated workouts |

## Slot

A place of an exercise in a routine, with an id that never changes: the log, notes and changes of weeks
point to it. An exercise can move or be swapped without losing its history.

Planned sets are one list with a type (`warmup`, `working`, `drop`, `partial`, `hold`, `myoRep`,
`extension`). Effort is `rir`, reps in reserve, and **always optional**; RPE is shown as 10 − RIR. A warm-up
never has it.

- **Percent of a maximum.** A set may say `percent` (`"75"`, `"75-80"`), of the slot's exercise or of
  `percentOf`. The maximum is the best Epley estimate of the last 120 days, and the weight is rounded down
  to what can be loaded. Without a known maximum only the percent is shown.
- **Supersets** are neighbouring slots with the same `superset` letter, trained in rounds.
- **A list instead of a weight** (`input: choice`): band colours, machine levels. The list says whether later
  is harder or easier, so records and tips work.

## Weeks

A `ProgramWeek` holds only what differs from the base day: `patches` (JSON merge patches by slot id),
`order`, `dayNames`. A slot that exists only in some weeks lists them in `weeks`. A day whose exercises are
all in other weeks is not part of the week.

## A run of a program

- Only one program runs at a time. The next day is computed from the log, unless the lifter picks another.
- A change "from now on" is a `SlotChange` over the program, not an edit of it; the original stays.
- Skipped days and what is left of last week: [ADR 0007](adr/0007-program-day-skip.md).

## Workout

- A workout carries what it needs to be read later: the position in the run, or a copy of the plan.
- Order of exercises, swaps "only today" and removed sets belong to the workout, not to the plan.
- Pauses: [ADR 0006](adr/0006-workout-pause.md).

## Exercise library

`app/assets/library/exercises.json`, built from `app/tool/library/exercises.json` by
`dart run tool/build_exercise_library.dart`. A library exercise has the id `lib.<number>`. What a name alone
does not say, such as which library exercise a program means, is decided by hand in
`exercise_links.json`. Names and steps in other languages are beside it.

A photo the lifter takes of an exercise stays on the phone.

## Ready-made plans

Programs, folders of routines and starter templates that come with the app:
[PROGRAM_CATALOG.md](PROGRAM_CATALOG.md).

## Training week

`planned_sessions` holds what the lifter wants to do on a calendar day: strength, cardio or an explicit day
of rest. A program and single routines share the week with cardio and activities of the lifter's own; the
planner moves around what is fixed.

## Coaching

A coach works on the client's own data; there is no copy: [ADR 0001](adr/0001-coaching-links.md).

## Health

Sleep, readiness and training load are in [WELLNESS.md](WELLNESS.md).
