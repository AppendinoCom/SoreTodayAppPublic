#!/bin/sh
# The jobs of compose.yaml on the database, over its socket:
#   database.sh roles        the logins (roles.sql)
#   database.sh migrations   every migration this database does not have yet, oldest first
set -eu

run() {
  psql --no-psqlrc --quiet --set ON_ERROR_STOP=1 --username postgres --dbname postgres "$@"
}

# The table is the one the Supabase CLI keeps, so either can go on where the other stopped.
migrations() {
  run --command "
    create schema if not exists supabase_migrations;
    create table if not exists supabase_migrations.schema_migrations (
      version text not null primary key, statements text[], name text
    );"
  for file in /migrations/*.sql; do
    migration=$(basename "$file" .sql)
    version=${migration%%_*}
    applied=$(run --tuples-only --no-align \
      --command "select 1 from supabase_migrations.schema_migrations where version = '$version'")
    [ "$applied" = 1 ] && continue
    echo "migration $migration"
    run --single-transaction --file "$file" --command "
      insert into supabase_migrations.schema_migrations (version, name)
      values ('$version', '${migration#*_}')"
  done
}

case "${1:-}" in
  roles) run --file /deploy/roles.sql ;;
  migrations) migrations ;;
  *) echo "usage: database.sh roles|migrations" >&2 && exit 2 ;;
esac
