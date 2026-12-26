# Sore Today

A workout tracker. An app for iPhone and Android, a web portal, and a server that keeps them in step,
with an open API and an MCP server for AI assistants. The app also works alone, with everything on
the phone and no account.

This repository is all of it, and you can run the server yourself.

| Folder | What it is |
|---|---|
| `app/` | the app (Flutter), with its Apple Watch app and widgets |
| `web/` | the web portal (React, Vite) |
| `api/` | the API (TypeScript, Fastify): sync, REST, sign-in for connected apps |
| `mcp/` | the MCP server; it runs inside the API |
| `db/` | the database: Postgres with row-level security, as migrations |
| `deploy/`, `compose.yaml` | a server of your own |
| `docs/` | how it works and why |

## Start a server

You need Docker with Compose 2.24 or newer, a few GB of free disk and a few minutes for the first build. Clone this repository, then in its folder:

```bash
docker compose up --detach --build
```

Open <http://localhost:8080>, type your e-mail address and press **Send sign-in code**. A new server
sends no mail, so ask it for the code:

```bash
docker compose exec api sign-in-code you@example.com
```

Type the six digits and you are in. The account is made with the first code; the same command signs
you in on every other device.

There is nothing to fill in. The server makes its own passwords and keys on the first start and
answers only on this computer until you say otherwise.

## Make it reachable

The phone app needs `https`, so a server for your phone needs a name of its own. Copy the settings and
edit the first section, for a domain or for a proxy or tunnel you already have:

```bash
cp .env.example .env
```

```bash
docker compose up --detach --build
```

Before you open it to the internet, make your account and set `SIGN_UPS_CLOSED=true`.
[docs/SELF_HOSTING.md](docs/SELF_HOSTING.md) has mail, other ways to sign in, updates to Postgres and
what to do when something does not work.

## Connect the app

In the Sore Today app: **Profile → Account → Where your data lives → Another server**, and type the
address of your server. The app shows the server's name; confirm it and sign in with a code. What is
on the phone goes to your account and stays on the phone too.

## Connect an assistant

Any assistant that speaks MCP can read your training, plan it and log sets. Give it the address

```
https://<your server>/mcp
```

It opens your server in the browser and you decide whether it may change things or only read. The
steps for each assistant are in the web portal under **Connect AI**. An assistant that runs in the
cloud reaches only a server that is on the internet; one on this computer also reaches
`http://localhost:8080/mcp`. The tools are in [docs/MCP.md](docs/MCP.md).

## Back up, update, remove

A backup is one file with everything on the server. Keep it on another machine:

```bash
deploy/backup.sh
```

```bash
deploy/restore.sh backups/<file>
```

An update brings the tables up to date by itself. Make a backup first:

```bash
git pull
```

```bash
docker compose up --detach --build
```

This removes the server **with all its data**:

```bash
docker compose down --volumes --rmi local
```

## Work on the code

[docs/LOCAL_DEV.md](docs/LOCAL_DEV.md) gets the parts running for development and builds the app against
your server. [CONTRIBUTING.md](CONTRIBUTING.md) says what a change needs.

## Pictures of the exercises

An exercise shows the still of its YouTube video, or a plain tile. Pictures from an exercise dataset
can be turned on; they belong to Gym visual and neither this licence nor the dataset's covers them.
The right to use them is for whoever turns them on to arrange:
[docs/EXERCISE_PICTURES.md](docs/EXERCISE_PICTURES.md).

## Licence

The code is under the [GNU Affero General Public License, version 3](LICENSE). If people use your
changed version over a network, offer them its source: set `SOURCE_URL` and the web portal shows the
link. Work of others in this repository is listed in [NOTICE.md](NOTICE.md).

The name Sore Today and its logo are not part of the licence. An app you publish needs a name, a logo
and an id of its own ([how](docs/LOCAL_DEV.md#publish-an-app-of-your-own)).
