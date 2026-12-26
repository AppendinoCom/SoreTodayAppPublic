# 0004 – Sharing a plan by a link

## Decision

1. **A share is a snapshot** of a program, of routines or of a folder, made by the server in the app's plan file
   format. Later changes do not show until the owner refreshes it.
2. **The link** is `<web>/p/<slug>`: ten characters without look-alikes from a random source. Anybody with the link
   sees the plan without signing in. A share may also be *listed* in the public library of the server.
3. **Revoking deletes the row.** The link then answers 404 like one that never existed.
4. **Ids in a snapshot are rewritten** (`s.<slug>.…`), so adding a shared plan never overwrites one the lifter has,
   and adding it again updates the same copy.
5. **Adding** goes through the ordinary merge of a plan file: in the app on the device, so it needs no account; on the
   web through `POST /v1/plan-imports`.
6. **From a link to the API:** the web serves `/.well-known/soretoday.json` with the address of its API. The app asks
   it and reads the share without a token, so a link of any server works in any app.
7. **Limits:** the public endpoints count requests per address (`PUBLIC_RATE_LIMIT_PER_MINUTE`). Behind a proxy set
   `TRUST_PROXY=true`, or everybody shares one limit.

## Consequences

The library is not moderated. Whoever runs a server open to others is responsible for what is listed; a share is
taken down by deleting its row in `app.plan_shares`. How links open the app is in
[PUBLIC_LINKS.md](../PUBLIC_LINKS.md).
