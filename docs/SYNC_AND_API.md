# Sync and API

The app is **local-first**: everything is in its own database and works without a network. The server is a
copy of the lifter's data, through which devices agree and over which the public API and the MCP server
work. The rules are in `api/src/engine/sync/`, the endpoints in `api/src/features/`, the schema in
`db/supabase/migrations/`. The app's side is [SYNC_CLIENT.md](SYNC_CLIENT.md).

The contract with every endpoint is `api/openapi/openapi.json`; a running web portal shows it under
**Developer**.

## Collections

One table for each kind of row, all in the schema `app`: `exercises`, `gyms`, `settings`, `programs`,
`program_runs`, `slot_changes`, `routine_folders`, `routines`, `workouts`, `workout_exercises`,
`logged_sets`, `exercise_notes`, `progress_resets`, `week_plan_days`, `day_moves`, `planned_sessions`,
`body_weights`, `body_measurements`, `wellness_days`, `wellness_check_ins`, `day_notes`. Names of columns
are the same in the database, in sync and in the endpoints.

What the app treats as one document is one JSON document here: a program, a routine, the plan of a free
workout, a planned session, a wellness day. The server checks the frame and keeps the rest as it came, so a
newer app may add a field before the server knows it. The log is in columns, because statistics read it.

The bundled exercise library is not in the database. The API reads the same file as the app; an exercise of
the library is sent only while the lifter has changed something on it.

Every synced row begins with

| Column | Meaning |
|---|---|
| `user_id` | the owner; deleting the account deletes everything |
| `id` | made on the device (UUID v7), unique for the lifter |
| `updated_at` | when it was last written, by the writer's clock, cut to the server's |
| `deleted_at` | a deleted row stays as a mark for the other devices |
| `seq` | the number of its last change, from one sequence |

Moments are ISO 8601 in UTC with six decimals and are compared as text.

## How a device syncs

1. **Push** `POST /v1/sync/push`: whole rows as they are now, or that they are deleted. The answer lists the
   `rejected` ones with a reason and the row `current`, which the device keeps instead of its own.
2. **Pull** `GET /v1/sync/pull?cursor=N`: what changed after the cursor, oldest first, until `has_more` is
   false. The cursor is the number of a change, not a time, so a wrong clock never hides anything.

### Rules (`merge.ts`)

1. **The last write wins, row by row**, by `updated_at`. The same time keeps the server's row, so a batch sent
   twice changes nothing. An older row is `stale`.
2. **Deleting is a write.** A later write brings a deleted row back.
3. **Training is not lost.** Deleting a workout hides its sets and does not delete them; a deletion older than
   something living under the row is refused (`has_newer_child`). Two devices that logged the same set keep
   both; the later one moves to the next index (`adjusted`). Of two active runs the later one stays active.
4. A row whose parent is not on the server is refused (`missing_parent`); the device sends the parent too.
5. The same file imported on the web and in the app is one workout.
6. Batches run in one transaction, parents before children.
7. **An erased workout or program comes back only whole.** Erasing (below) empties what was deleted. A later
   change to an erased workout is refused with `erased` until the device sends all of it, marked `whole`.
8. **A workout sent `whole` replaces its copies**: a workout restored from a backup has new ids for its sets,
   and would otherwise have each of them twice (`whole-workouts.ts`).

A lifter whose plan is run by a coach gets `managed_read_only` for the plan and may go on logging
([ADR 0001](adr/0001-coaching-links.md)).

## Who may do what

- People sign in with Supabase Auth. The API checks the token's signature, issuer, audience and role.
- **Every request runs in a transaction as the role `authenticated` with the lifter's id**
  (`api/src/db/user-scope.ts`), so the row-level security policy `user_id = auth.uid()` applies to every
  query. A forgotten `where` returns nothing of anybody else.
- Three levels: a scope `read`, a scope `write`, and what only a signed-in session may do (sync, API keys,
  connected apps, deleting the account).
- A route also names the capability it needs ([ADR 0002](adr/0002-account-capabilities.md)).

**API keys** (`stk_…`) are made in the web portal, shown once and stored as a hash, with a scope and an optional
end. **Connected apps** sign in with OAuth ([ADR 0008](adr/0008-oauth-sign-in.md)). Both have limits per key and
per lifter.

Writes through REST and MCP go through the same rules as sync, so every device pulls them.

## Erasing history and wellness

`DELETE /v1/training-history` and `DELETE /v1/wellness-data` delete like any other write and then empty what was
deleted: sets are removed, of a workout only its id and the time of deletion stay, wellness days become empty.
The app does the same after its own bulk deletions with `POST /v1/sync/erase`. A single deleted workout is not
emptied; it can still come back.

## Deleting the account

`DELETE /v1/account` removes every row, key, connected app and share, ends coaching, revokes Sign in with Apple
where the server can, and removes the sign-in itself when the API has the key for it
(`SUPABASE_SERVICE_ROLE_KEY`). Without the key the answer says `auth_user: not_configured`. What is on the phone
stays there.
