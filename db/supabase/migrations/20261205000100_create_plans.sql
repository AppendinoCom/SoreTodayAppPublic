-- What a lifter plans with: exercises, gyms, settings, programs with their runs and changes, routines.
--
-- Every synced table has the same five columns in front:
--   user_id     the owner; rows go with the account
--   id          made on the device (or by an API client), unique per owner
--   updated_at  when the row was last written, by the writer's clock (never later than the server's)
--   deleted_at  set when the row was deleted; the row stays as a marker for the other devices
--   seq         the number of its last change (app.change_seq)
-- Rules of writing them: api/src/engine/sync, docs/SYNC_AND_API.md.

-- Exercises the lifter made, brought in with a program, or changed. The bundled library stays in the
-- app; `library_id` says which of its exercises this one is.
create table app.exercises (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  name text not null,
  primary_muscles text[] not null default '{}',
  secondary_muscles text[] not null default '{}',
  equipment text[] not null default '{}',
  video_url text,
  note text,
  substitution_ids text[] not null default '{}',
  -- How its sets are recorded by default; null is weight and reps.
  input_mode text,
  source text not null check (source in ('library', 'program', 'own')),
  library_id text,
  instructions text[] not null default '{}',
  is_archived boolean not null default false,
  primary key (user_id, id)
);
create index exercises_by_seq on app.exercises (user_id, seq);
select app.enable_owner_access('app.exercises');

create table app.gyms (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  name text not null,
  -- Ids of the equipment vocabulary.
  equipment text[] not null default '{}',
  -- Place in the lifter's list, from 0.
  position integer not null default 0,
  note text,
  primary key (user_id, id)
);
create index gyms_by_seq on app.gyms (user_id, seq);
select app.enable_owner_access('app.gyms');

-- One row per setting; `id` is its key and the value is any JSON value.
create table app.settings (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  value jsonb,
  primary key (user_id, id)
);
create index settings_by_seq on app.settings (user_id, seq);
select app.enable_owner_access('app.settings');

-- A program is one document (days, weeks that patch them, schedule, techniques): the app edits and
-- resolves it as a whole, weeks refer to slots inside it by id, so it is stored whole as JSON.
-- `original` is the document as it was brought in, kept so edits can be taken back; null for a
-- program the lifter made.
create table app.programs (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  name text not null,
  document jsonb not null,
  original jsonb,
  primary key (user_id, id)
);
create index programs_by_seq on app.programs (user_id, seq);
select app.enable_owner_access('app.programs');

-- The lifter's run through a program; `id` is the program's id, so a program has at most one.
create table app.program_runs (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  cycle integer not null,
  -- The program the lifter follows now; the server keeps at most one run active.
  is_active boolean not null,
  started_at timestamptz not null,
  paused_at timestamptz,
  -- The day the lifter moved "up next" to and when; all three null while the run follows the log.
  next_week_number integer,
  next_day_id text,
  next_set_at timestamptz,
  primary key (user_id, id),
  foreign key (user_id, id) references app.programs (user_id, id) on delete cascade
);
create index program_runs_by_seq on app.program_runs (user_id, seq);
select app.enable_owner_access('app.program_runs');

-- A change the lifter made to a slot of a program, in force from a cycle, week and day on.
create table app.slot_changes (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  program_id text not null,
  slot_id text not null,
  cycle integer not null,
  week_number integer not null,
  day_id text not null,
  -- JSON merge patch of the slot; null goes back to the program's own plan.
  patch jsonb,
  changed_at timestamptz,
  primary key (user_id, id),
  foreign key (user_id, program_id) references app.programs (user_id, id) on delete cascade
);
create index slot_changes_by_seq on app.slot_changes (user_id, seq);
create index slot_changes_by_program on app.slot_changes (user_id, program_id);
select app.enable_owner_access('app.slot_changes');

-- A routine outside any program. `document` is the routine (slots with their planned sets): the
-- editor reads and writes it as one piece and a workout copies it whole, so it is stored whole.
create table app.routines (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  name text not null,
  document jsonb not null,
  -- Place in the lifter's list, from 0.
  sort_order integer not null default 0,
  created_at timestamptz not null,
  -- When the lifter last changed the routine itself (not its place in the list).
  edited_at timestamptz not null,
  primary key (user_id, id)
);
create index routines_by_seq on app.routines (user_id, seq);
select app.enable_owner_access('app.routines');
