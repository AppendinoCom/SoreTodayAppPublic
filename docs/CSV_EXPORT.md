# CSV export

*Settings → Data → **Export CSV***

The export gives the lifter their log as spreadsheet files, and this app's importer reads `workouts.csv` back (Settings → Data → Import from another app → Sore Today CSV). The JSON backup ("Export a backup") stays the way to restore everything; the CSV is for spreadsheets and for moving the training log.

Code:

- `app/lib/domain/export/csv_format.dart` – quoting, numbers, dates (pure Dart),
- `app/lib/domain/export/csv_columns.dart` – column names, shared by the writer and the reader,
- `app/lib/domain/export/csv_export.dart` – the files from `CsvExportInput` (pure Dart); `wellness_csv.dart` – `wellness.csv`,
- `app/lib/data/csv_export_service.dart` – reads the database, writes the files on another isolate (`Isolate.run`), zips them,
- `app/lib/domain/import/sore_today_reader.dart` – the importer (`ForeignFormat.soreToday`),
- `api/src/engine/export/` – the same rules for the web (`GET /v1/csv-export/{file}`), held together with the app by `fixtures/csv-export.json`; `api/src/engine/import/` – the importer.

On the web (Settings → Import and export) each file is downloaded on its own, without a zip. In its `wellness.csv` (`GET /v1/csv-export/wellness`, held to the app by `fixtures/wellness-csv.json`) Sleep, Readiness and Strain are the ones the phone wrote for the day, so a day older than its snapshots has none.

## Files and packaging

| File | Rows | Made when |
|---|---|---|
| `workouts.csv` | one per logged set | at least one set is logged |
| `body_weight.csv` | one per weigh-in | at least one weigh-in |
| `measurements.csv` | one per body measurement | at least one measurement |
| `wellness.csv` | one per day with a stored wellness day or a check-in | at least one such day |

Only files with rows are made. One file is shared as it is; two or more go into one `sore_today_csv_YYYY-MM-DD.zip`. With nothing logged the app says "There is nothing to export yet." and shares nothing.

## Format

- RFC 4180: comma-separated, CRLF line ends, a field with a comma, a quote, a line break or a space at either end is quoted and its quotes are doubled.
- UTF-8 **with** a byte order mark, so Excel shows accents and other non-English letters right. Numbers, LibreOffice and Google Sheets ignore it; the importer skips it.
- Dates `YYYY-MM-DD`, moments `YYYY-MM-DD HH:MM:SS` on the phone's clock (no zone) – every spreadsheet reads them as dates.
- Decimals always with `.`, whatever the phone's language; no thousands separator; trailing zeros dropped (`82.5`, `100`).
- An empty cell means "not logged". A zero is never written for "nothing".

## workouts.csv

Header (in this order):

```
workout_id,start_time,end_time,duration_seconds,workout_name,program,program_week,exercise,set_type,set_order,weight,weight_unit,weight_text,reps,rir,rpe,seconds,distance,distance_unit,rest_seconds,incline_percent,level,cadence,heart_rate,calories,elevation_m,pool_length_m,laps,stroke,effort,exercise_notes,readiness
```

| Column | Holds | Importer |
|---|---|---|
| `workout_id` | the app's id of the workout; rows with the same id are one workout | groups rows; the imported workout's id is made from it (`import.<hash>`), so importing the same file again replaces, not duplicates |
| `start_time` | when the workout started | `startedAt` (required) |
| `end_time` | when it was finished; empty while under way | `completedAt` (else the start) |
| `duration_seconds` | `end_time − start_time` in seconds | not read (follows from the two) |
| `workout_name` | the free workout's / routine's name, or the program day's name | the workout's name |
| `program` | the program's name for a day of a program run | not read (an imported workout is a free workout) |
| `program_week` | week of the program run; empty for a program without weeks | not read |
| `exercise` | the exercise's name as the lifter sees it | matched by name: the lifter's own exercises, then the library; unknown names become own exercises |
| `set_type` | `warmup`, `working`, `drop`, `partial`, `hold`, `myo_rep`, `extension` | the set's kind (`normal`/empty read as `working`); an unknown value skips the row |
| `set_order` | 1-based position among the sets **of the same type** of that exercise | not read: the rows' order gives it |
| `weight` | the weight in the lifter's unit (kg to 3 decimals, lb to 0.1 as shown in the app) | kilograms, to the gram |
| `weight_unit` | `kg` or `lb`; empty when there is no weight | the unit of the row's weight (default kg) |
| `weight_text` | a load that is no weight, e.g. a band colour | kept as is |
| `reps` | repetitions | kept |
| `rir` | reps in reserve as logged (may be `0` or `1.5`) | kept – wins over `rpe` |
| `rpe` | `10 − rir`; empty when RIR is not logged (the app logs RIR only where the plan asks for it) | used only when `rir` is empty: RIR = `10 − rpe` |
| `seconds` | a hold's or a cardio set's time | kept |
| `distance` | the distance in the lifter's distance unit (6 decimals) | metres, to the centimetre |
| `distance_unit` | `km` or `mi` (also `m` is read); empty without a distance | |
| `rest_seconds` | rest actually taken after the set | kept |
| `incline_percent`, `level`, `cadence`, `heart_rate`, `calories`, `elevation_m`, `pool_length_m`, `laps`, `stroke`, `effort` | the cardio set's `CardioMetrics` (stroke: `freestyle`, `breaststroke`, `backstroke`, `butterfly`, `mixed`; effort 1–10) | kept |
| `exercise_notes` | the lifter's notes on the exercise written during the workout (or for its program day), one per line | one note on the exercise, dated at the workout's start |
| `readiness` | the level of the workout's Readiness mark: `hold` (*Keep weights*) or `lighter` (*Go lighter*, or easier cardio); empty for an ordinary workout ([wellness/READINESS_PLAN.md](wellness/READINESS_PLAN.md) §11.8). The mark's band and score are not written | not read |

Decisions:

- **Workouts without a logged set** (started and abandoned, or all exercises skipped) have no row and are not exported – a row per set has nothing to say about them. Skipped exercises likewise.
- The workout has no notes of its own in this app, so there is no workout-notes column.
- Importing this file into the same app adds the workouts as **free workouts next to the originals** (it does not overwrite the program days); it is meant for moving to another install or account, not for restore – that is the JSON backup. The web leaves out the workouts of the file that are still in the log, says how many they are, and takes in the rest.
- Pounds: the weight is written as the app shows it (0.1 lb), so a re-import may differ by up to ~25 g from the stored kilograms.

## body_weight.csv

`date,weight,unit` – the day (`YYYY-MM-DD`), the weight in the lifter's unit (`kg`, or `lb` to 0.1), oldest first.

## measurements.csv

`date,kind,value,unit` – the day; the kind as its API name (`body_fat`, `neck`, `shoulders`, `chest`, `waist`, `hips`, `biceps_left`, `biceps_right`, `forearm_left`, `forearm_right`, `thigh_left`, `thigh_right`, `calf_left`, `calf_right`); the value to 0.1 in `cm` (lifter in kg) or `in` (lifter in lb), body fat in `%`. Oldest first, kinds in the order above within a day.

Body weight and measurements are not imported from CSV (the JSON backup carries them).

## wellness.csv

One row per day with a stored wellness day or a morning check-in, oldest first; columns in `WellnessColumns.all` (`app/lib/domain/export/wellness_csv.dart`), described in [WELLNESS.md](WELLNESS.md) §1.7: the night, the day's values, the check-in answers, `sleep_score`, `readiness` and `strain` as calculated at export, and last `readiness_answer`: what the lifter answered to the day's Readiness offer (`hold`, `lighter`, `asPlanned`, `move`, `rest`), empty without an answer ([wellness/READINESS_PLAN.md](wellness/READINESS_PLAN.md) §11.8). An answer alone makes no row. Health data: the file goes only where the lifter sends it. Not imported (the JSON backup carries it).
