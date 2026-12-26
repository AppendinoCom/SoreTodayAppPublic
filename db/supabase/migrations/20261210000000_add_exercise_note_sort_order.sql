-- The lifter's order of an exercise's notes (app schema 25): 0 first, and the first is the note a
-- workout shows on the exercise. Null for a note never placed (every note written before this, and
-- notes from older apps, which send nothing); those follow the placed ones, newest first, so old
-- notes keep the order they had. A new note is placed first; editing a note keeps its place.
alter table app.exercise_notes
  add column sort_order integer check (sort_order >= 0);
