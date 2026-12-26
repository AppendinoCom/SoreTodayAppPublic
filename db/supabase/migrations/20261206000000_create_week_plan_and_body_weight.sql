-- The lifter's standing week, the workouts moved within a week, and weigh-ins (app schema 11:
-- app/lib/data/db/week_tables.dart). Same five columns in front as every synced table; see
-- 20261205000100_create_plans.sql.

-- One row per weekday that has a routine; `id` is the weekday, '1' (Monday) to '7' (Sunday). A
-- weekday without a live row is a rest day.
create table app.week_plan_days (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (id in ('1', '2', '3', '4', '5', '6', '7')),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  -- Not a foreign key: the routine may be deleted, and the day then reads as a rest day.
  routine_id text not null,
  primary key (user_id, id)
);
create index week_plan_days_by_seq on app.week_plan_days (user_id, seq);
select app.enable_owner_access('app.week_plan_days');

-- The workout of `from_day` trained on `to_day` instead, within the same week, without touching
-- the standing week. The moves of a week apply in the order they were made.
create table app.day_moves (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  from_day date not null,
  to_day date not null,
  moved_at timestamptz not null,
  primary key (user_id, id)
);
create index day_moves_by_seq on app.day_moves (user_id, seq);
select app.enable_owner_access('app.day_moves');

-- Weigh-ins in kilograms. The app keeps at most one per day; the server does not enforce it (two
-- devices may weigh in on the same day offline), readers take the latest written one.
create table app.body_weights (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  day date not null,
  kilograms double precision not null check (kilograms > 0 and kilograms < 1000),
  primary key (user_id, id)
);
create index body_weights_by_seq on app.body_weights (user_id, seq);
create index body_weights_by_day on app.body_weights (user_id, day desc);
select app.enable_owner_access('app.body_weights');

-- Distance of a set, in meters (cardio: rowing, running, carries). Null for a set without one.
alter table app.logged_sets add column meters double precision check (meters >= 0);
