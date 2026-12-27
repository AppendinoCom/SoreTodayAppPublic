# 0002 – What an account may do

## Context

Servers differ in what they let an account do. A lock in a client is removed by whoever builds the client, so only
the server can decide. A server of one's own should have everything open without touching the code.

## Decision

1. **Five capabilities**, named for what they open: `sync` (the data on the server), `api` (keys, and with them the
   API and MCP), `coach` (acting for clients), `coach_api` (the same with a key or through MCP), `publish` (public
   links). Clients ignore a name they do not know.
2. **One place.** `CapabilityProvider.of(userId, needed)` in `api/src/features/capabilities`. Nothing else in the
   code asks why an account may do something.
3. **`ENTITLEMENTS_MODE=open`**, the default: every account has every capability. `managed` needs a part of the
   server that decides, which this repository does not have; without it the server does not start.
4. **A route declares** its capability beside its access: `app.auth('write')`, `app.requires('sync')`. A route that
   forgets stops the server from starting. A refusal is `403 capability_required` with the name.
5. **Never locked:** signing in, reading the capabilities, exporting one's data, deleting the account, revoking
   keys, ending coaching. Losing a capability deletes nothing.
6. **Clients read** `GET /v1/account/capabilities` and never work a capability out for themselves.
7. **Clients cope with a refusal.** The app pauses sync, keeps the data and says that this account has no sync on
   this server. It shows no price.
8. *I am a coach* in the settings only shows the coach's screens; it grants nothing.
