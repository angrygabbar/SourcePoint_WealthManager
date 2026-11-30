#!/usr/bin/env bash
set -Eeuo pipefail

db_container="${SOURCEPOINT_DB_CONTAINER:-sourcepoint_db_dev}"
backup_dir="${WEALTH_MANAGER_BACKUP_DIR:-$HOME/.config/sourcepoint/backups/wealth-manager}"
stamp="$(date -u +%Y%m%dT%H%M%SZ)"
destination="$backup_dir/sourcepoint_wealth_manager_$stamp.dump"

if ! docker inspect "$db_container" >/dev/null 2>&1; then
  echo "SourcePoint database container is not available." >&2
  exit 2
fi

db_user="$(docker exec "$db_container" sh -c 'printf "%s" "$POSTGRES_USER"')"
db_name="$(docker exec "$db_container" sh -c 'printf "%s" "$POSTGRES_DB"')"
if [[ -z "$db_user" || -z "$db_name" ]]; then
  echo "Could not determine the SourcePoint database name and user." >&2
  exit 2
fi

umask 077
mkdir -p "$backup_dir"
docker exec "$db_container" pg_dump -U "$db_user" -d "$db_name" -Fc > "$destination"
if [[ ! -s "$destination" ]]; then
  rm -f "$destination"
  echo "The database backup file is empty." >&2
  exit 2
fi

docker exec -i "$db_container" pg_restore --list < "$destination" >/dev/null
echo "Verified SourcePoint database backup: $(basename "$destination")"
