-- The logins of the server, at every start: what is missing is created, the passwords are set to
-- those `prepare` made. Roles belong to the whole database server and are in no backup, so all of
-- them are here, also the one a migration would create.
\set auth_password `cat /secrets/auth-password`
\set api_password `cat /secrets/api-password`

-- The roles of the row-level security policies (as in every Supabase project) and the two logins:
-- of the sign-in, and of the API, which can only become `authenticated`.
select format('create role %I %s', name, attributes)
from (values
  ('anon', 'nologin'),
  ('authenticated', 'nologin'),
  ('service_role', 'nologin bypassrls'),
  ('supabase_auth_admin', 'login noinherit'),
  ('soretoday_api', 'login noinherit nobypassrls')
) as wanted (name, attributes)
where not exists (select from pg_roles where rolname = name)
\gexec

alter role supabase_auth_admin password :'auth_password';
alter role supabase_auth_admin set search_path = auth;
alter role soretoday_api password :'api_password';
grant authenticated to soretoday_api with inherit false, set true;

create schema if not exists auth authorization supabase_auth_admin;
grant create on database postgres to supabase_auth_admin;
grant usage on schema auth to anon, authenticated, service_role;
