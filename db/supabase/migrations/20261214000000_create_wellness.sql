-- Wellness days and morning check-ins (app schema 28 and 29: app/lib/data/db/wellness_tables.dart;
-- docs/WELLNESS.md 1.7 and 6.3). Same five columns in front as every synced table; see
-- 20261205000100_create_plans.sql.
--
-- Health data (GDPR article 9): sleep, heart values and the lifter's answers. They reach the server
-- only when the lifter syncs, and the API never writes them to a log.

-- What the phone's health store said about one calendar day: the night that ended on it and the
-- day's signals (HRV, night heart rate, breathing, SpO2, temperature, steps...). One row a day:
-- `id` is the day (`2026-12-13`), the same as `day`. `document` is the app's `WellnessDay`
-- (camelCase, every field optional; keys the server does not know are kept as they come) and its
-- `scores`, the snapshot the writing device computed: `{algorithm, sleep, sleepNeeded, readiness,
-- readinessBand, bodySignalsOff}`. The server never computes a score; it answers from the snapshot.
create table app.wellness_days (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (id ~ '^\d{4}-\d{2}-\d{2}$'),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  day text not null check (day = id),
  document jsonb not null default '{}'::jsonb check (jsonb_typeof(document) = 'object'),
  primary key (user_id, id)
);
create index wellness_days_by_seq on app.wellness_days (user_id, seq);
select app.enable_owner_access('app.wellness_days');

-- The lifter's morning check-in of one day: soreness, how rested, stress, and for a night the
-- health store does not have, bedtime, wake time and sleep quality, with resting heart rate and
-- HRV typed by hand. Kept apart from `wellness_days`, so a late re-read of the health store never
-- touches an answer. One row a day, `id` = `day`; `document` is the app's `CheckIn` (camelCase).
create table app.wellness_check_ins (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (id ~ '^\d{4}-\d{2}-\d{2}$'),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  day text not null check (day = id),
  document jsonb not null default '{}'::jsonb check (jsonb_typeof(document) = 'object'),
  primary key (user_id, id)
);
create index wellness_check_ins_by_seq on app.wellness_check_ins (user_id, seq);
select app.enable_owner_access('app.wellness_check_ins');
