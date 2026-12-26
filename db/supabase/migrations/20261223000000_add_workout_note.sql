-- The lifter's note on a whole workout (app schema 33): how it went, what to change next time.
-- Null for none; old apps send nothing.
alter table app.workouts
  add column note text check (note is null or char_length(note) <= 5000);
