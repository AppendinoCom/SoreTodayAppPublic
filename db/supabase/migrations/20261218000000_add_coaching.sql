-- Trainer ("coach") mode: every lifter has a short shareable member ID, can be linked to a coach
-- (by member ID request or by an invite link), receives notifications, and an active coach may act
-- on the client's training data through the API (`X-SoreToday-Client`). Cross-user directory and
-- relationship tables are reached only by the API's own database role; client training rows stay
-- under the owner policies and gain their rows through `app.row_owner()`, which honours an
-- `act_as` claim only for an active coach/client relationship.

create table app.member_profiles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  member_id text not null unique check (member_id ~ '^[A-HJ-NP-Z2-9]{8}$'),
  display_name text check (display_name is null or length(display_name) between 1 and 80),
  created_at timestamptz not null,
  updated_at timestamptz not null
);
select app.enable_owner_access('app.member_profiles');

create table app.coaching_relationships (
  id uuid primary key,
  coach_user_id uuid not null references auth.users (id) on delete cascade,
  client_user_id uuid not null references auth.users (id) on delete cascade,
  status text not null check (status in ('pending', 'active', 'ended', 'declined')),
  initiated_by text not null check (initiated_by in ('coach', 'invite')),
  created_at timestamptz not null,
  accepted_at timestamptz,
  ended_at timestamptz,
  ended_by uuid,
  check (coach_user_id <> client_user_id),
  check (status <> 'active' or accepted_at is not null),
  check (status not in ('pending', 'declined') or accepted_at is null),
  check (status not in ('ended', 'declined') or ended_at is not null)
);
-- One active coach per client; one open (pending or active) link per pair. Ended rows stay as history.
create unique index coaching_one_active_client
  on app.coaching_relationships (client_user_id) where status = 'active';
create unique index coaching_one_open_pair
  on app.coaching_relationships (coach_user_id, client_user_id) where status in ('pending', 'active');
create index coaching_relationships_by_coach
  on app.coaching_relationships (coach_user_id, status);
create index coaching_relationships_by_client
  on app.coaching_relationships (client_user_id, status);
alter table app.coaching_relationships enable row level security;
grant select on app.coaching_relationships to authenticated;
create policy coaching_relationships_participant_read on app.coaching_relationships
  for select to authenticated
  using (coach_user_id = (select auth.uid()) or client_user_id = (select auth.uid()));

create table app.coach_invites (
  id uuid primary key,
  coach_user_id uuid not null references auth.users (id) on delete cascade,
  email text check (email is null or length(email) between 3 and 320),
  -- SHA-256 of the one-time invite token; the token itself is shown once, when it is made.
  token_hash text not null unique check (token_hash ~ '^[0-9a-f]{64}$'),
  created_at timestamptz not null,
  expires_at timestamptz not null,
  accepted_at timestamptz,
  accepted_by uuid references auth.users (id) on delete set null,
  accepted_relationship_id uuid references app.coaching_relationships (id) on delete set null,
  revoked_at timestamptz,
  check (accepted_at is null or accepted_by is not null)
);
create index coach_invites_by_coach on app.coach_invites (coach_user_id, created_at desc);
alter table app.coach_invites enable row level security;
grant select on app.coach_invites to authenticated;
create policy coach_invites_owner_read on app.coach_invites
  for select to authenticated
  using (coach_user_id = (select auth.uid()));

create table app.coach_notifications (
  id uuid primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  kind text not null check (
    kind in ('coach_request', 'client_joined', 'request_declined', 'coach_ended', 'client_left')
  ),
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null,
  read_at timestamptz
);
create index coach_notifications_by_user on app.coach_notifications (user_id, created_at desc);
select app.enable_owner_access('app.coach_notifications');

-- The API's own login role reaches the cross-user coaching tables; the API checks every access
-- with the signed-in actor's id. In production the role is `soretoday_api` (migration 20261206000300).
do $$
declare
  target text;
begin
  foreach target in array array[
    'member_profiles', 'coaching_relationships', 'coach_invites', 'coach_notifications'
  ] loop
    execute format('grant select, insert, update, delete on app.%I to soretoday_api', target);
    execute format(
      'create policy api_coach_access on app.%I for all to soretoday_api using (true) with check (true)',
      target
    );
  end loop;
end
$$;

-- The data owner of this transaction: the signed-in lifter, or the client named by the `act_as`
-- claim when an active coaching relationship lets the coach act for them. Security definer so
-- the policy can read the relationship table; the search path is pinned.
create function app.row_owner() returns uuid
language sql
stable
security definer
set search_path = app, pg_temp
as $$
  select case
    when claims.act_as is null then auth.uid()
    when exists (
      select 1
      from app.coaching_relationships r
      where r.coach_user_id = auth.uid()
        and r.client_user_id = claims.act_as::uuid
        and r.status = 'active'
    ) then claims.act_as::uuid
    else null
  end
  from (
    select nullif(
      coalesce(nullif(current_setting('request.jwt.claims', true), '')::jsonb, '{}'::jsonb) ->> 'act_as',
      ''
    ) as act_as
  ) claims
$$;
revoke all on function app.row_owner() from public, anon;
grant execute on function app.row_owner() to authenticated;

-- Synced training collections honour app.row_owner(), and so does sync_heads: the shared row
-- writer locks and advances the data owner's change counter on every write, a coach's included.
-- The personal account tables (api_keys, member_profiles, coach_notifications) and the health
-- tables (body_measurements, wellness_days, wellness_check_ins; GDPR article 9) stay strictly
-- owner-only (`auth.uid()`), so a coach's `act_as` never reaches them, whatever the API allows.
do $$
declare
  target text;
begin
  foreach target in array array[
    'exercises', 'gyms', 'settings', 'programs', 'program_runs', 'slot_changes', 'routine_folders',
    'routines', 'workouts', 'workout_exercises', 'logged_sets', 'exercise_notes', 'progress_resets',
    'week_plan_days', 'day_moves', 'planned_sessions', 'body_weights', 'sync_heads'
  ] loop
    execute format('drop policy owner_all on app.%I', target);
    execute format(
      'create policy owner_all on app.%I for all to authenticated '
      'using (user_id = app.row_owner()) with check (user_id = app.row_owner())',
      target
    );
  end loop;
end
$$;
