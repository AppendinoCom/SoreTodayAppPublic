-- What a Supabase database has before our migrations run and the migrations rely on: the roles of the
-- Data API and the auth schema with its users and auth.uid(). Used only by the in-process test
-- database (postgres-harness.ts); a real Supabase project (and `supabase start`) has all of it.
create role anon nologin;
create role authenticated nologin;
create role service_role nologin bypassrls;

create schema auth;
grant usage on schema auth to anon, authenticated, service_role;

create table auth.users (
  id uuid primary key,
  email text,
  email_confirmed_at timestamptz,
  created_at timestamptz not null default now()
);

-- Same body as Supabase's auth.uid().
create function auth.uid() returns uuid
language sql stable as $$
  select coalesce(
    nullif(current_setting('request.jwt.claim.sub', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'sub')
  )::uuid
$$;
