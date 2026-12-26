# Security

## Report a vulnerability

Use **Security → Report a vulnerability** of this repository on GitHub, or write to
contact@soretoday.app. Please do not open a public issue. Say what an attacker can do, the steps, and
the version (the commit). Try it on a server of your own, never on accounts of other people.

Fixes go into the newest version only.

## What the server relies on

- Every request to the data runs in the database as the person who is signed in; row-level security
  policies on every table decide what it can reach, not the code above them.
- The API logs in to the database as a role that owns nothing. The administrator's key of the sign-in
  is known to the API alone, and the door to the server refuses the addresses it is for.
- API keys, codes and tokens of connected apps are stored as hashes. A connected app can neither make
  keys nor delete the account.
- Health data stays on the phone until its owner turns *Sync health data* on, and is never logged. A
  coach does not see it.

## Your own server

- The secrets are made on the first start and are in Docker volumes, not in `.env`. A backup file has
  no passwords in it, but it does have everybody's training and e-mail address.
- Close sign-ups before you open the server to the internet, unless everybody may have an account.
- Whoever may run `docker` on the machine can sign in as anyone.
- Update: `git pull`, then `docker compose up --detach --build`.
