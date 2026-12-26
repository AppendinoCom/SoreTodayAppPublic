# 0007 – Skipping a day of a program, and what is left of last week

## Context

A lifter with four days a week trained three. On Monday the app offered only Friday's workout and did not ask whether
to catch up or to begin the new week.

## Decision

1. **Data.** A run has `skipped_days`: cycle, week, day and when. Records of all cycles stay; only the current one
   counts.
2. **State of a day:** done > skipped > in progress > rest > up next / planned. A done day is never skipped. A skipped
   day does not count as trained, and the week plans `total − skipped`.
3. **Up next** passes over done and skipped days.
4. **What is left of last week** exists when the week of the day that is up next has its first workout in an earlier
   calendar week, by the lifter's time zone and first weekday. A week that has not begun has nothing left.
5. **Settings**, synced: `program.weekLeftover` is `ask` (the default), `carry_on` or `next_week`;
   `program.weekLeftoverAnswer` remembers the answer for a week.
6. **What Today does** (`app/lib/domain/run/leftover_behavior.dart`, `api/src/engine/plan/week-leftover.ts`): asks,
   goes on and says so once, or skips the rest and says what it skipped, with Undo.
7. **The question does not block.** It is a card with *Start week 7*, *Do Day 4* and *Later*, each with Undo.
8. **Skipping by hand:** on Today, on the page of the day and in the program. Before it happens, the sheet says what
   comes next. *Do it anyway* brings the day back and puts it up next.
9. **API:** `POST /v1/program-runs/{id}/skip` (`day` or `rest_of_week`), `/unskip`, `GET …/days`; `GET /v1/plan/today`
   has `leftover`.
10. **A coach** may skip a day for a client, and a client may skip their own. The coach's feed shows it.
11. **Watch and widgets** follow the same "up next".

## Rejected

A blocking dialog (the lifter would have to answer before seeing the day), moving only the pointer (the week would
still count the day as open), an empty workout (it would spoil the statistics), and skipping always by itself.

`fixtures/program-skip.json` has the cases both the app and the API are tested with. A skipped day that has a workout
in progress keeps it.
