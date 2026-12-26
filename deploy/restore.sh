#!/usr/bin/env bash
# deploy/restore.sh <file of backup.sh>
# Puts a backup in place of everything that is on this server, also on a new one. The file goes in
# whole or not at all; then the server starts and brings the tables up to its version.
set -euo pipefail

[[ -f "${1:-}" ]] || { echo "usage: deploy/restore.sh <file of backup.sh>" >&2; exit 2; }
file=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
cd "$(dirname "${BASH_SOURCE[0]}")/.."

read -r -p "This replaces all accounts and training on this server with $file. Type yes: " answer
[[ "$answer" == yes ]] || { echo "Nothing changed." >&2; exit 1; }

docker compose stop web api auth
# Starts the database if it is not running, and makes the logins the backup speaks of.
docker compose run --rm --build roles
docker compose exec -T database bash -c '
  set -o pipefail
  {
    echo "drop schema if exists app, auth, supabase_migrations cascade;"
    pg_restore --file=- || echo "do \$\$ begin raise exception \$m\$the backup cannot be read\$m\$; end \$\$;"
  } | psql --no-psqlrc --quiet --set ON_ERROR_STOP=1 --single-transaction \
    --username postgres --dbname postgres > /dev/null
' < "$file"
docker compose up --detach --build
