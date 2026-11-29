#!/usr/bin/env bash

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if [[ "$(pwd)" != "$SCRIPT_DIR" ]]; then
  echo "Script must be run from $SCRIPT_DIR" >&2
  exit 1
fi

docker compose exec ttrss-backups /etc/periodic/weekly/backup
