#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if [[ "$(pwd)" != "$SCRIPT_DIR" ]]; then
  echo "Script must be run from $SCRIPT_DIR" >&2
  exit 1
fi

docker compose exec -it ttrss-backups /bin/sh -c '
set -eu
LC_ALL=C
export LC_ALL

set --
for file in /backups/*.sql.gz; do
  [ -f "$file" ] || continue
  set -- "$@" "$file"
done

if [ "$#" -eq 0 ]; then
  echo "No .sql.gz backups found in /backups" >&2
  exit 1
fi

printf "Available backups (newest last):\n"
i=1
for file do
  printf "  %s) %s\n" "$i" "$file"
  i=$((i + 1))
done

printf "Select a backup [%s]: " "$#"
IFS= read -r choice || exit 1
choice=${choice:-$#}
case "$choice" in
  *[!0-9]*|"") echo "Invalid selection" >&2; exit 1 ;;
esac
if [ "$choice" -lt 1 ] || [ "$choice" -gt "$#" ]; then
  echo "Selection out of range" >&2
  exit 1
fi

i=1
for file do
  if [ "$i" -eq "$choice" ]; then
    selected=$file
    break
  fi
  i=$((i + 1))
done

printf "This will DELETE EVERYTHING in the database and restore %s.\nType RESTORE to continue: " "$selected"
IFS= read -r confirm || exit 1
if [ "$confirm" != RESTORE ]; then
  echo "Restore cancelled"
  exit 1
fi

export PGPASSWORD="${TTRSS_DB_PASS:?TTRSS_DB_PASS is not set}"
psql -h ttrss-db -U "$TTRSS_DB_USER" "$TTRSS_DB_NAME" -v ON_ERROR_STOP=1 -e -c "drop schema public cascade; create schema public"
zcat "$selected" | psql -h ttrss-db -U "$TTRSS_DB_USER" "$TTRSS_DB_NAME" -v ON_ERROR_STOP=1
'
