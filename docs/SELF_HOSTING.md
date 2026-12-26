# A server of your own

The [README](../README.md) starts one. This page is the rest: what runs, the settings, and what to do
when something does not work.

## What runs

```
browser, app, assistant
        │  one address
        ▼
      web ──────────► the web portal (files)
        ├── /auth/v1 ─► auth      sign-in, Supabase Auth
        └── /v1, /mcp ► api       API and MCP server
                          │
                       database   Postgres 17
```

Three short jobs run at every start, in this order: `prepare` checks the settings and makes the secrets
once, `roles` sets up the logins of the database, `migrations` adds the tables that are missing. They
end by themselves; `docker compose ps --all` shows them as exited with 0.

The images are pinned to exact versions. No container runs as root, and only `web` has ports on your
machine. Together they may take at most about 1.3 GB of memory; the build needs more while it runs.

## Settings

All of them are in [`.env.example`](../.env.example), with what each does. After a change of `.env`:

```bash
docker compose up --detach --build
```

`--build` matters: the web portal has the address of the server built in.

### The address

`PUBLIC_URL` is the one address for people, the app and assistants. Three cases:

- **This computer only.** Nothing to set: `http://localhost:8080`. If 8080 is taken, set `HTTP_PORT`
  and put the same port into `PUBLIC_URL`.
- **A domain that points to this machine.** Uncomment the five lines in `.env`. Certificates come from
  Let's Encrypt and renew themselves; ports 80 and 443 have to be reachable from the internet.
- **A proxy, tunnel or private network that already gives you `https`.** Set only `PUBLIC_URL` and send
  the traffic to `http://127.0.0.1:8080`. The proxy has to pass on the `Host` header and
  `X-Forwarded-For`.

Change the address later and everybody signs in again, because sign-ins belong to an address.

### Mail

With `SMTP_HOST` set, sign-in codes are mailed and nobody needs you. `SMTP_FROM` is the sender. The text
of the mail is `db/supabase/templates/otp.html`.

Without mail, whoever may run commands on the server hands the codes out:

```bash
docker compose exec api sign-in-code someone@example.com
```

Ask for the code in the browser or the app first, then run the command: each new code ends the one
before it. A code works once, within an hour.

### Who may come in

While sign-ups are open, anybody who reaches the server and receives a code has an account.
`SIGN_UPS_CLOSED=true` stops that. The command above still makes an account for an address that has
none; run it once to make the account and, when the person has asked for a code, again to read it.

### Google and Apple

The server can offer both, with keys from your own developer accounts. Put this into
`compose.override.yaml` beside `compose.yaml`, which Docker reads by itself and git ignores:

```yaml
services:
  auth:
    environment:
      GOTRUE_EXTERNAL_GOOGLE_ENABLED: 'true'
      GOTRUE_EXTERNAL_GOOGLE_CLIENT_ID: <client id>
      GOTRUE_EXTERNAL_GOOGLE_SECRET: <client secret>
      GOTRUE_EXTERNAL_GOOGLE_REDIRECT_URI: https://train.example.com/auth/v1/callback
```

and set `AUTH_PROVIDERS=email,google` in `.env`, so that the app and the portal show the button. For
Apple the names are the same with `APPLE`.

## Backups

`deploy/backup.sh [folder]` writes one file while the server runs: accounts, training, plans, connected
apps. The secrets and the certificates are not in it, and need not be. For a backup every night, run it
from cron and copy the file to another machine.

`deploy/restore.sh <file>` replaces everything on the server with the file, or nothing if the file is
damaged. To move to another machine, start with a clone and your `.env` there and restore. People sign
in again, because the new server has keys of its own.

Try a restore before you need one.

## Updates

```bash
deploy/backup.sh
```

```bash
git pull
```

```bash
docker compose up --detach --build
```

New tables come by themselves. There is no way back to an older version except its backup. After the
update, new settings may be in `.env.example`; the old `.env` keeps working.

A new major version of Postgres cannot read the files of the old one. When an update brings one, the
release says so: make a backup with the old version, remove the volume `soretoday_database`, start the
new version and restore.

## When something does not work

```bash
docker compose ps --all
```

```bash
docker compose logs --tail 50 prepare roles auth migrations api web
```

| What you see | What it is |
|---|---|
| `prepare` ended with an error | A setting is wrong; its log says which. |
| "port is already allocated" | Another program has 8080 or 8443. Set `HTTP_PORT`, `HTTPS_PORT` and the port in `PUBLIC_URL`. |
| The app says it cannot use the server | The address is not `https`, or `https://<your server>/v1/instance` does not open in the phone's browser. |
| The code is refused | A newer one was asked for. Take the last one. |
| "Too many requests" when signing in | The limit against guessing codes, counted per address; wait a few minutes. Behind a proxy without `X-Forwarded-For` everybody shares it. |
| No certificate | Ports 80 and 443 do not reach this machine, or the domain points elsewhere: `docker compose logs web`. |
| An assistant cannot connect | It runs in the cloud and your server is not on the internet, or `PUBLIC_URL` is not the address you gave it. |

To try everything at once, with an account that is deleted in the end (it needs Node and stops the server
for a moment):

```bash
node deploy/try-server.mjs
```

To look into the database:

```bash
docker compose exec database psql --username postgres
```

## Without Docker

Any Supabase project works in place of `database` and `auth`: apply `db/supabase/migrations` to it, set
the variables of [`api/.env.example`](../api/.env.example), run `node api/dist/server.js` after a build,
and serve `web/dist`, built with the variables of [`web/.env.example`](../web/.env.example), from any web
server that answers unknown paths with `index.html`.
