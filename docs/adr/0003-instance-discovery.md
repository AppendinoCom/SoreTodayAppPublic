# 0003 – The app chooses its server while it runs

## Context

The app offers three homes for the data: only this device, the server the build came with, or any other Sore Today
server. For a server it needs the address of the API, the address of the sign-in and its public key.

## Decision

1. **One address says it all**, the address of the API. The app finds out the rest.
2. **`GET /v1/instance`**, open to everybody, cached for five minutes, no secrets: `name`, `api_version`, `commit`,
   `auth` (`kind`, `url`, `publishable_key`, `providers`), `urls` (`web`, `mcp`, `account`, `source`), `mcp_sign_in`
   and `entitlements`. `urls.source` is the source code of the running version, which AGPL-3.0 asks a network
   service to offer; the web shows it.
3. **The build's own server** comes from `--dart-define`. A build without one offers the device and another server.
4. **Another server:** the lifter types the address, the app shows the name and the host and signs in only after a
   confirmation. The document is untrusted: every address in it has to be `https`. Plain `http` is allowed for
   `localhost`, `127.0.0.1` and `::1` only, in every build, because a private network would carry the token in the
   clear.
5. **The choice is stored** on the device with a copy of the document, so a start needs no network.
6. **One server at a time.** Changing it signs out and forgets the account; the data on the device stays. A token
   of one server never goes to another.
7. **Sign-in** offers what `auth.providers` lists. It returns to `com.techcloud.soretoday://login-callback`, which
   the server has to allow. Sign in with Apple in the app is tied to the app's id, so another server usually has the
   code by e-mail only.
8. **`api_version`** is a whole number. The app refuses a newer one than it knows and asks to be updated.
9. The question is part of onboarding and can be changed in **Profile → Account → Where your data lives**.
10. The web portal and MCP belong to their server and do not choose one.
