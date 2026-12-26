# 0001 – Coach and client

## Context

A coach should plan a client's training and see how it goes, without the client giving away the account.

## Decision

1. **The data stays the client's.** A coach works on the client's own rows; there is no shared copy. A plan a
   coach gives is copied into the client's account, and later changes of the coach's original do not follow.
2. **A relationship** has two sides and a state: pending, active, ended, declined. A client has at most one
   active coach. The client always has to accept, and either side may end it at any time.
3. **Acting for a client** is the header `X-SoreToday-Client`. The API checks the relationship and gives the
   database the client as the owner of the rows (`app.row_owner()`); a made-up header reaches nothing.
4. **People find each other** by a member ID or an invite link. The link's token is shown once and stored as a
   hash.
5. The server mails no invites; the coach sends the link.
6. **While a coach runs the plan, the client only reads it.** Writes to programs, routines, folders and planned
   sessions return `403 managed_by_coach`, in sync `managed_read_only` with the server's row. The client still logs
   workouts and moves through the program.
7. **A coach does not see health data.** The header works only on training. Wellness, body measurements, settings,
   sync, backup, keys and the account refuse it (`400 client_scope_not_allowed`), and the policies of the health
   tables do not know `app.row_owner()` at all, so a mistake in the API would still show nothing. Readiness is left
   out of a workout the coach reads.

## Consequences

Endpoints a coach may call are listed in one place (`CLIENT_SCOPE_PATHS`). Coach mode, notes and the overview are
[ADR 0005](0005-coach-features.md).
