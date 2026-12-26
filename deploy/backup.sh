#!/usr/bin/env bash
# deploy/backup.sh [folder]
# Writes everything the server knows (accounts, training, plans) into one file, while it runs. The
# file is as private as the server itself. Put it on another machine; restore.sh reads it back.
set -euo pipefail
umask 077

mkdir -p "${1:-backups}"
folder=$(cd "${1:-backups}" && pwd)
cd "$(dirname "${BASH_SOURCE[0]}")/.."

file="$folder/soretoday-$(date +%Y-%m-%d-%H%M%S).dump"
trap 'rm -f "$file.part"' EXIT
docker compose exec -T database pg_dump --username postgres --format custom postgres > "$file.part"
mv "$file.part" "$file"
echo "$file"
