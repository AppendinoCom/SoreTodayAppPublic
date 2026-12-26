-- Coach features (docs/adr/0005-coach-features.md): a coach's note for a client's calendar day,
-- private notes about a client, and notifications about a client's training.

-- A coach's note for one calendar day of the client, or for one planned session of that day. The
-- row belongs to the client (`user_id`), like every row a coach writes for them (ADR 0001 point 1),
-- so it reaches the client's devices through sync and stays there offline. Only the coach writes
-- `body`; the client's devices may set `read_at` and nothing else (the API keeps the rest).
create table app.day_notes (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  day date not null,
  -- The planned session of that day the note is about; null for the day as a whole.
  planned_session_id text check (planned_session_id is null or length(planned_session_id) <= 200),
  body text not null check (length(body) between 1 and 2000),
  -- Who wrote it, as the client sees it: the coach's user id and display name at writing time.
  author_id uuid not null,
  author_name text check (author_name is null or length(author_name) between 1 and 80),
  written_at timestamptz not null,
  -- When the client marked it read; a new body clears it.
  read_at timestamptz,
  primary key (user_id, id)
);
create index day_notes_by_seq on app.day_notes (user_id, seq);
create index day_notes_by_day on app.day_notes (user_id, day);
select app.enable_owner_access('app.day_notes');
drop policy owner_all on app.day_notes;
create policy owner_all on app.day_notes for all to authenticated
  using (user_id = app.row_owner()) with check (user_id = app.row_owner());

-- What a coach keeps about a client for themselves. The client never sees it; only the API role
-- reaches the table and the API checks the coach on every access.
create table app.coach_client_notes (
  id uuid primary key,
  coach_user_id uuid not null references auth.users (id) on delete cascade,
  client_user_id uuid not null references auth.users (id) on delete cascade,
  body text not null check (length(body) between 1 and 4000),
  created_at timestamptz not null,
  updated_at timestamptz not null
);
create index coach_client_notes_by_pair
  on app.coach_client_notes (coach_user_id, client_user_id, created_at desc);
alter table app.coach_client_notes enable row level security;
grant select, insert, update, delete on app.coach_client_notes to soretoday_api;
create policy api_coach_access on app.coach_client_notes
  for all to soretoday_api using (true) with check (true);

-- A client finished a workout, or let a planned session pass. Made when the coach reads, once per
-- event: `dedupe_key` names the event (`workout:<client>:<id>`, `missed:<client>:<id>:<day>`).
alter table app.coach_notifications drop constraint coach_notifications_kind_check;
alter table app.coach_notifications add constraint coach_notifications_kind_check check (
  kind in (
    'coach_request', 'client_joined', 'request_declined', 'coach_ended', 'client_left',
    'workout_finished', 'planned_missed'
  )
);
alter table app.coach_notifications add column dedupe_key text
  check (dedupe_key is null or length(dedupe_key) <= 300);
create unique index coach_notifications_once
  on app.coach_notifications (user_id, dedupe_key) where dedupe_key is not null;
