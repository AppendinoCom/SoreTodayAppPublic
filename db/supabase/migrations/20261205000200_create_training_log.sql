-- What a lifter did: workouts with their exercises and sets, notes and progress resets.
-- The five columns in front of every table are explained in 20261205000100_create_plans.sql.

create table app.workouts (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  started_at timestamptz not null,
  completed_at timestamptz,
  -- Position in a program run; all four null for a workout outside a program.
  program_id text,
  cycle integer,
  week_number integer,
  day_id text,
  -- The plan a workout outside a program carries: a copy of the routine it follows, changed as the
  -- lifter adds and removes exercises and sets. A copy, so later edits of the routine leave it alone.
  plan jsonb,
  -- The routine it was started from, if any; that routine may be gone by now.
  routine_id text,
  name text,
  primary key (user_id, id),
  check (
    (program_id is null and cycle is null and week_number is null and day_id is null)
    or (program_id is not null and cycle is not null and week_number is not null and day_id is not null)
  )
);
create index workouts_by_seq on app.workouts (user_id, seq);
create index workouts_by_start on app.workouts (user_id, started_at desc, id desc);
select app.enable_owner_access('app.workouts');

create table app.workout_exercises (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  workout_id text not null,
  position integer not null,
  -- Not a foreign key: it may be an exercise of the bundled library, which the server does not hold.
  exercise_id text not null,
  -- The slot of the plan it was done for; null for an exercise added on top of the plan.
  slot_id text,
  skipped boolean not null default false,
  -- Sets added on top of the plan: set type to count.
  extra_sets jsonb,
  primary key (user_id, id),
  foreign key (user_id, workout_id) references app.workouts (user_id, id) on delete cascade
);
create index workout_exercises_by_seq on app.workout_exercises (user_id, seq);
create index workout_exercises_by_workout on app.workout_exercises (user_id, workout_id);
create index workout_exercises_by_exercise on app.workout_exercises (user_id, exercise_id);
select app.enable_owner_access('app.workout_exercises');

create table app.logged_sets (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  workout_exercise_id text not null,
  type text not null,
  -- Position among the sets of the same type of its exercise, from 0.
  set_index integer not null check (set_index >= 0),
  weight double precision,
  weight_text text,
  reps integer,
  -- How long a static hold was kept.
  seconds integer,
  -- Reps in reserve. Optional by design: a warm-up never has it, other sets only where the plan asks.
  rir double precision,
  rest_seconds_actual integer,
  logged_at timestamptz not null,
  modified_at timestamptz,
  primary key (user_id, id),
  foreign key (user_id, workout_exercise_id)
    references app.workout_exercises (user_id, id) on delete cascade
);
create index logged_sets_by_seq on app.logged_sets (user_id, seq);
-- Not unique: the server settles two live sets in one place itself (the later one stays), and a
-- unique index would fail a push that moves two sets past each other.
create index logged_sets_by_place on app.logged_sets (user_id, workout_exercise_id, type, set_index);
select app.enable_owner_access('app.logged_sets');

create table app.exercise_notes (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  exercise_id text not null,
  body text not null,
  created_at timestamptz not null,
  edited_at timestamptz,
  -- Where in a program run it was written; all four null outside a program.
  program_id text,
  cycle integer,
  week_number integer,
  day_id text,
  primary key (user_id, id)
);
create index exercise_notes_by_seq on app.exercise_notes (user_id, seq);
create index exercise_notes_by_exercise on app.exercise_notes (user_id, exercise_id);
select app.enable_owner_access('app.exercise_notes');

-- The moment a lifter restarted the progress baseline of an exercise; `id` is the exercise's id.
create table app.progress_resets (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  reset_at timestamptz not null,
  primary key (user_id, id)
);
create index progress_resets_by_seq on app.progress_resets (user_id, seq);
select app.enable_owner_access('app.progress_resets');
