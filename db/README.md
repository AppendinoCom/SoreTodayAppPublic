# db

Postgres and Supabase Auth. The schema is only in `supabase/migrations/`; the tables are in the schema `app`, which
only the API reaches, always as the role `authenticated` under row-level security.

```bash
corepack pnpm --filter @soretoday/db start      # sign-in :54321, database :54322, Studio :54323, mailbox :54324
corepack pnpm --filter @soretoday/db reset      # an empty database with all migrations
corepack pnpm --filter @soretoday/db gen-types  # the types of the API; needs nothing running
corepack pnpm --filter @soretoday/db stop
```

- A migration that is published never changes; write a new one. It has to work with the API that is still running.
- Every new table gets `select app.enable_owner_access('app.<table>')`.
- A synced table begins with `user_id, id, updated_at, deleted_at, seq` and is listed in
  `api/src/engine/sync/collections.ts`.
