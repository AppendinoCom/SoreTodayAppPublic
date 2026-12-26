-- Sets the lifter took out of one workout (a swipe on the set's row, app schema 22): set type to
-- the indexes taken out among the sets of that type, planned or added. The plan keeps them; in the
-- workout they are not shown, and a progression reads them as not done. Null when none were taken
-- out; old apps send nothing and store null.
alter table app.workout_exercises
  add column removed_sets jsonb;
