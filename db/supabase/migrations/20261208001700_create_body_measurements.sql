-- Body measurements of the lifter (app schema 17: app/lib/data/db/body_tables.dart). Same five
-- columns in front as every synced table; see 20261205000100_create_plans.sql.

-- One measurement of one part of the body on a day: `value` is in centimetres for a length and
-- in percent for `body_fat`. The app keeps at most one per day and kind; the server does not
-- enforce it (two devices may measure on the same day offline), readers take the latest written
-- one. `kind` is open so a newer app can add kinds without a migration.
create table app.body_measurements (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  day date not null,
  kind text not null check (kind ~ '^[a-z][a-z0-9_]{0,39}$'),
  value double precision not null check (value > 0 and value < 1000),
  primary key (user_id, id)
);
create index body_measurements_by_seq on app.body_measurements (user_id, seq);
create index body_measurements_by_day on app.body_measurements (user_id, day desc);
select app.enable_owner_access('app.body_measurements');
