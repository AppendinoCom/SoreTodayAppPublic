-- Sign in with Apple: the refresh token Apple gave for each account that signed in with Apple in the
-- app, kept only so that deleting the account can revoke it at Apple (App Review Guideline
-- 5.1.1(v)). The app hands over the one-time code, the API exchanges it; `client_id` is the app the
-- token belongs to, which is also who has to revoke it. One row per account, replaced by a newer
-- sign-in. Not synced, not in any backup, and never logged: it is a credential.
create table app.apple_sign_in_tokens (
  user_id uuid primary key references auth.users (id) on delete cascade,
  refresh_token text not null check (length(refresh_token) between 1 and 4096),
  client_id text not null check (length(client_id) between 1 and 200),
  updated_at timestamptz not null
);

-- Only the API reads it, as its own login role. The lifter's role gets nothing, not even the own row:
-- nobody needs to see the token.
alter table app.apple_sign_in_tokens enable row level security;
grant select, insert, update, delete on app.apple_sign_in_tokens to soretoday_api;
create policy api_only on app.apple_sign_in_tokens
  for all to soretoday_api using (true) with check (true);
