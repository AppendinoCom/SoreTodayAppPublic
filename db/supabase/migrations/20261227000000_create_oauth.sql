-- Apps a lifter let in by signing in (OAuth 2.1, docs/adr/0008-oauth-sign-in.md): an AI assistant
-- connects to the MCP server with its address only. Nobody copies a key.
--
-- Three things: a grant is one connected app, a code is the minute between "Allow" on the web and
-- the app fetching its tokens, a token is what the app then sends. Codes and tokens are kept like
-- API keys: a visible prefix to find them by and a SHA-256 hash, never the secret. Not synced.
-- Disconnecting deletes the grant and its tokens with it.
create table app.oauth_grants (
  user_id uuid not null references auth.users (id) on delete cascade,
  id uuid not null,
  -- What the app calls itself, and where its sign-in went back to. The name is the app's own claim.
  client_name text not null check (length(client_name) between 1 and 100),
  redirect_host text not null check (length(redirect_host) between 1 and 300),
  client_id text not null check (length(client_id) between 1 and 8000),
  -- `write` always comes with `read`.
  scopes text[] not null check (
    cardinality(scopes) > 0 and scopes <@ array['read', 'write']::text[]
  ),
  -- The address the tokens are for (RFC 8707): the MCP server of this instance.
  resource text not null,
  created_at timestamptz not null,
  -- Kept to within a minute, like that of an API key.
  last_used_at timestamptz,
  primary key (user_id, id)
);
select app.enable_owner_access('app.oauth_grants');

create table app.oauth_codes (
  user_id uuid not null references auth.users (id) on delete cascade,
  prefix text primary key check (prefix ~ '^stc_[0-9a-f]{12}$'),
  secret_hash text not null check (secret_hash ~ '^[0-9a-f]{64}$'),
  client_id text not null check (length(client_id) between 1 and 8000),
  client_name text not null check (length(client_name) between 1 and 100),
  redirect_uri text not null check (length(redirect_uri) between 1 and 2000),
  -- PKCE, S256 only.
  code_challenge text not null check (code_challenge ~ '^[A-Za-z0-9_-]{43}$'),
  scopes text[] not null check (
    cardinality(scopes) > 0 and scopes <@ array['read', 'write']::text[]
  ),
  resource text not null,
  expires_at timestamptz not null,
  -- The grant it was exchanged for; a second exchange ends that grant.
  grant_id uuid
);
create index oauth_codes_by_user on app.oauth_codes (user_id);
select app.enable_owner_access('app.oauth_codes');

create table app.oauth_tokens (
  user_id uuid not null references auth.users (id) on delete cascade,
  grant_id uuid not null,
  prefix text primary key check (prefix ~ '^st[ar]_[0-9a-f]{12}$'),
  secret_hash text not null check (secret_hash ~ '^[0-9a-f]{64}$'),
  kind text not null check (kind in ('access', 'refresh')),
  expires_at timestamptz not null,
  -- When a refresh token was exchanged for the next one.
  used_at timestamptz,
  foreign key (user_id, grant_id) references app.oauth_grants (user_id, id) on delete cascade
);
create index oauth_tokens_by_grant on app.oauth_tokens (user_id, grant_id);
select app.enable_owner_access('app.oauth_tokens');

-- Before anyone is known the API's login role finds a code or a token by its prefix and notes when
-- a grant was last used, as it does for API keys (20261206000300_create_api_login_role.sql).
grant select on app.oauth_codes, app.oauth_tokens to soretoday_api;
grant select, update (last_used_at) on app.oauth_grants to soretoday_api;
create policy oauth_code_lookup on app.oauth_codes for select to soretoday_api using (true);
create policy oauth_token_lookup on app.oauth_tokens for select to soretoday_api using (true);
create policy oauth_grant_lookup on app.oauth_grants for select to soretoday_api using (true);
create policy oauth_grant_touch on app.oauth_grants
  for update to soretoday_api using (true) with check (true);
