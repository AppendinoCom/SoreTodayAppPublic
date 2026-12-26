-- Cardio details of a logged set (app schema 16): incline, machine level, cadence, average heart
-- rate and calories, as one JSON object (keys incline, level, cadence, hr, kcal). Null for a set
-- without any, which is every strength set. Time and distance stay in seconds and meters.
alter table app.logged_sets
  add column cardio jsonb check (cardio is null or jsonb_typeof(cardio) = 'object');
