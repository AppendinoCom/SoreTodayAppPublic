-- Days of a program run the lifter chose not to train (app schema 35, ADR 0007): a list of
-- {cycle, week_number, day_id, skipped_at}. Up next steps over them and they read "Skipped"
-- instead of staying planned behind the run. Training a day anyway takes its entry away.
-- Old apps send no list and get an empty one.
alter table app.program_runs
  add column skipped_days jsonb not null default '[]'::jsonb
    check (jsonb_typeof(skipped_days) = 'array');
