# Ready-made plans

The app comes with programs, folders of routines and starter templates. They are its own files in
`app/assets/`; the API reads the same ones and keeps no copy in the database.

| File | What |
|---|---|
| `programs/index.json` | what each plan is: type, days a week, weeks, level, for whom, goal, split, equipment |
| `programs/<id>.json` | the plan, in the format of a program document |
| `programs/former_exercises.json` | optional: what earlier versions said about their exercises, so an update knows them |
| `templates/plans.json` | starter routines and programs |

- **Type:** `program` (its weeks differ), `specialization` (one muscle group, beside other training) or
  `routines` (a folder without weeks).
- **Days a week** come from ordinary weeks; a deload or a test week does not count.
- `visibility` is `everyone` or `owner`. A plan that says nothing is its owner's alone: the app and the API leave
  it out, unless the account is in `PLAN_CATALOG_OWNER_IDS`.
- An added plan is a copy. When a plan gets a new version, the lifter is shown what changed and may take it;
  changes of their own stay.

To add a plan, write its file, add it to the index and run the tests of the catalogue. A plan has to be written
by you. Do not retell a program that is sold.

A file of any program can also be opened in the app: export one to see the format.
