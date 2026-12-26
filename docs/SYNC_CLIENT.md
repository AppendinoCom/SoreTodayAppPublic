# Sync in the app

The protocol and the server are in [SYNC_AND_API.md](SYNC_AND_API.md). Pure rules are in
`app/lib/domain/sync/`, I/O in `app/lib/data/sync/` and `app/lib/data/account/`, screens in
`app/lib/features/settings/account/`.

- **No account without a server.** A build knows a server from `--dart-define`, or the lifter types one
  ([ADR 0003](adr/0003-instance-discovery.md)). Without either the app never uses the network for its data.
- **Outbox.** Triggers of SQLite on every synced table write the collection, the id and the time of a change into
  `sync_outbox`, one line for a row. They rest while the app writes what it pulled.
- **A round** pushes batches of up to 1000 rows, parents first, answers `missing_parent` and `erased` by sending
  the parent or the whole workout, takes `current` for what was refused, then pulls until there is no more. Each
  page is written in one transaction. A row changed on the device in the meantime stays and goes up next time.
- **When:** at the start and on return to the app, after a workout ends, five seconds after the last change, and
  on *Sync now*. It never blocks the screen; without a network changes wait.
- **Only on the device:** theme, language, sounds, keeping the screen awake, reminders, the choice of the server.
- **Accounts and what is on the device.** The first sign-in gives the data of the device to the account. Signing
  out leaves it there. Another account on a device with data asks: back up, replace, or sign out again. Two
  accounts are never mixed. Deleting the account leaves the data on the phone, belonging to nobody.
- **Health data** (wellness days, check-ins, answers to Readiness) goes up only with *Sync health data* on. Until
  then it waits in the outbox; deletions always go.
- **A client of a coach** keeps the server's version of the plan when a change is refused and is told once.
