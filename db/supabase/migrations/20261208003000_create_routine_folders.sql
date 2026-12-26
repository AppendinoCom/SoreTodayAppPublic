-- Routine folders (app schema 19: app/lib/data/db/tables.dart). Same five columns in front as
-- every synced table; see 20261205000100_create_plans.sql.

-- A named folder the lifter files their own routines in (routines of a program stay with their
-- program). The folders' order is `sort_order`; routines keep their own `sort_order`, so the
-- routines of one folder stand in the order those numbers give them.
create table app.routine_folders (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  updated_at timestamptz not null,
  deleted_at timestamptz,
  seq bigint not null,
  name text not null check (length(name) between 1 and 200),
  -- Place among the folders, from 0.
  sort_order integer not null default 0,
  created_at timestamptz not null,
  -- When the lifter last renamed the folder (not its place in the list).
  edited_at timestamptz not null,
  primary key (user_id, id)
);
create index routine_folders_by_seq on app.routine_folders (user_id, seq);
select app.enable_owner_access('app.routine_folders');

-- The folder a routine is filed in; null for none. No foreign key, as everywhere in the synced
-- tables: a folder deleted on one device leaves the routine unfiled on the others until that
-- device writes it again, and a routine whose folder is gone reads as unfiled.
alter table app.routines add column folder_id text check (length(folder_id) between 1 and 200);
