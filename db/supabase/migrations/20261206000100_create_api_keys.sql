-- Keys of the public API and the MCP server. A key is shown to the lifter once, when it is made;
-- the server keeps only its SHA-256 hash and a visible prefix (`stk_<12 hex>`) to find it by and to
-- show in lists. A key acts for its owner under the same row-level security as the owner's app.
-- Not synced: keys are made and revoked with a signed-in session only (docs/SYNC_AND_API.md).
create table app.api_keys (
  user_id uuid not null references auth.users (id) on delete cascade,
  id uuid not null,
  name text not null check (length(name) between 1 and 100),
  prefix text not null unique check (prefix ~ '^stk_[0-9a-f]{12}$'),
  key_hash text not null check (key_hash ~ '^[0-9a-f]{64}$'),
  -- `write` always comes with `read`.
  scopes text[] not null check (
    cardinality(scopes) > 0 and scopes <@ array['read', 'write']::text[]
  ),
  created_at timestamptz not null,
  -- Kept to within a minute, so a busy key does not write on every request.
  last_used_at timestamptz,
  revoked_at timestamptz,
  primary key (user_id, id)
);
create index api_keys_by_user on app.api_keys (user_id, created_at desc);
select app.enable_owner_access('app.api_keys');
