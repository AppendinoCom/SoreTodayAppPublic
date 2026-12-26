-- All Sore Today tables live in the non-public schema `app`. The schema is not exposed through the Supabase
-- Data API (config.toml: api.schemas), so only the API server (direct Postgres connection) reaches it.
--
-- The API server runs every query of a request as the role `authenticated` with the user's id in
-- `request.jwt.claims` (api/src/db/user-scope.ts), so the row-level security policies below are what
-- keeps a lifter's rows to themselves, not only the WHERE clauses of the server. `anon` gets nothing.
create schema if not exists app;

revoke all on schema app from public, anon;
grant usage on schema app to authenticated;

alter default privileges in schema app revoke all on tables from public, anon;
alter default privileges in schema app revoke all on sequences from public, anon;
alter default privileges in schema app revoke all on functions from public, anon, authenticated;

-- One number line for every change of every synced row. A device remembers the last number it has seen
-- (its cursor) and asks for what came after it; see docs/SYNC_AND_API.md.
create sequence app.change_seq as bigint;
grant usage on sequence app.change_seq to authenticated;

-- The owner of a row and nobody else may read or write it. Called once for every table of this schema.
create function app.enable_owner_access(target regclass) returns void
language plpgsql as $$
begin
  execute format('alter table %s enable row level security', target);
  execute format(
    'create policy owner_all on %s for all to authenticated '
    'using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()))',
    target
  );
  execute format('grant select, insert, update, delete on %s to authenticated', target);
end;
$$;

-- How far a lifter's changes have been numbered. A push locks the row, numbers its rows from
-- app.change_seq and moves `seq` past them in the same transaction, so a pull that reads `seq` first
-- never sees a number whose transaction is still open.
create table app.sync_heads (
  user_id uuid primary key references auth.users (id) on delete cascade,
  seq bigint not null default 0
);
select app.enable_owner_access('app.sync_heads');
