-- Planned sessions of the weekly plan (app: domain/week_planner/planned_session.dart). Same five
-- columns in front as every synced table; see 20261205000100_create_plans.sql.

-- One item of the lifter's holistic week, placed on a calendar day: a strength session, a cardio
-- session or an explicit rest day. `day` is the calendar day where the lifter lives
-- (`2026-12-09`); several items of one day stand in the order of `sort_order`. `document` holds
-- the details the app plans with (title, minutes, the reason code it words, the program day or
-- routine of a strength session, the type, modality and zone of a cardio session, the workout
-- started from it); the server checks its frame and keeps the rest as it comes.
create table app.planned_sessions (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  day text not null check (day ~ '^\d{4}-\d{2}-\d{2}$'),
  kind text not null check (kind in ('strength', 'cardio', 'rest')),
  -- Place within the day, from 0.
  sort_order integer not null default 0 check (sort_order >= 0),
  document jsonb not null default '{}'::jsonb check (jsonb_typeof(document) = 'object'),
  created_at timestamptz not null,
  -- When the lifter last changed the item.
  edited_at timestamptz not null,
  primary key (user_id, id)
);
create index planned_sessions_by_seq on app.planned_sessions (user_id, seq);
create index planned_sessions_by_day on app.planned_sessions (user_id, day);
select app.enable_owner_access('app.planned_sessions');
