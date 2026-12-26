-- The role the API server logs in as (DATABASE_URL), instead of `postgres`, which owns every table
-- and passes by row-level security. This one can do two things only:
--   * become `authenticated` for a request (api/src/db/user-scope.ts), where the owner policies of
--     every table apply; it does not inherit its rights, so outside a request it reaches no rows;
--   * find an API key by its prefix and note its last use, before anyone is known
--     (api/src/features/api-keys/api-keys.repository.ts `findByPrefix`, `touch`).
-- The password is not set here: it is a secret, set on the server and kept in the API service's
-- environment only. Without one the role cannot log in.
do $$
begin
  if not exists (select from pg_roles where rolname = 'soretoday_api') then
    create role soretoday_api login noinherit nobypassrls;
  end if;
end
$$;

grant authenticated to soretoday_api with inherit false, set true;
grant usage on schema app to soretoday_api;

grant select, update (last_used_at) on app.api_keys to soretoday_api;
create policy api_key_lookup on app.api_keys for select to soretoday_api using (true);
create policy api_key_touch on app.api_keys for update to soretoday_api using (true) with check (true);
