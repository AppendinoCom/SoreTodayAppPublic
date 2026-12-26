-- Public links to a snapshot of a program or of routines (docs/adr/0004-public-sharing.md).
--
-- A share is a copy taken when it is made or refreshed, not a view of the lifter's rows: `plan` is a
-- whole plan file (format soretoday.plan, app/lib/domain/export/plan_file.dart) with the custom
-- exercises it uses and nothing personal. Not synced, like API keys: made, changed and revoked
-- through the API only. Revoking deletes the row, so a revoked link reads like one that never was.
create table app.plan_shares (
  user_id uuid not null references auth.users (id) on delete cascade,
  id uuid not null,
  -- The public part of the link (`<web>/p/<slug>`), kept readable so the owner can show it again.
  slug text not null unique check (slug ~ '^[a-z2-9]{10}$'),
  kind text not null check (kind in ('program', 'routines')),
  -- What the snapshot is taken from, to refresh it: `{"program": id}`, `{"routines": [ids]}` or
  -- `{"folder": id}`.
  source jsonb not null,
  name text not null check (length(name) between 1 and 200),
  -- The name shown as author; null shows none.
  author_name text check (author_name is null or length(author_name) between 1 and 80),
  -- Listed in the public library; otherwise only the link finds it.
  listed boolean not null default false,
  plan jsonb not null,
  -- What a list shows: days, weeks, exercises, muscles (api/src/engine/plan-file/plan-summary.ts).
  summary jsonb not null,
  created_at timestamptz not null,
  -- When the snapshot was last taken.
  updated_at timestamptz not null,
  primary key (user_id, id)
);
create index plan_shares_by_user on app.plan_shares (user_id, created_at desc);
create index plan_shares_listed on app.plan_shares (created_at desc, id) where listed;
select app.enable_owner_access('app.plan_shares');

-- Reading a share needs nobody signed in: the API's own login role reads every row (a revoked one is
-- gone) and nothing else; owners change their shares under the owner policy above.
grant select on app.plan_shares to soretoday_api;
create policy plan_shares_public_read on app.plan_shares for select to soretoday_api using (true);
