-- A workout can be paused (app schema 34): its clock and the rest timer stop, and its time
-- leaves the pauses out. paused_seconds sums the pauses already ended; paused_at is when the
-- pause going on now began, null while the workout runs. Old apps send neither.
alter table app.workouts
  add column paused_seconds integer not null default 0 check (paused_seconds >= 0),
  add column paused_at timestamptz;
