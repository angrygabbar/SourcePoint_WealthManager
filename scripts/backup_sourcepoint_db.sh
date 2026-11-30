#!/usr/bin/env bash
set -Eeuo pipefail

backup_dir="${WEALTH_MANAGER_BACKUP_DIR:-$HOME/.config/sourcepoint/backups/wealth-manager}"
stamp="$(date -u +%Y%m%dT%H%M%SZ)"
destination="$backup_dir/sourcepoint_wealth_manager_$stamp.dump"
script_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$script_dir/lib/sourcepoint_db.sh"
sourcepoint_db_settings

umask 077
mkdir -p "$backup_dir"
chmod 700 "$backup_dir"
cleanup_empty_backup() {
  if [[ -f "$destination" && ! -s "$destination" ]]; then
    rm -f "$destination"
  fi
}
trap cleanup_empty_backup EXIT

docker exec "$SOURCEPOINT_DB_CONTAINER" pg_dump -U "$SOURCEPOINT_DB_USER" \
  -d "$SOURCEPOINT_DB_NAME" -Fc > "$destination"
if [[ ! -s "$destination" ]]; then
  rm -f "$destination"
  echo "The database backup file is empty." >&2
  exit 2
fi

docker exec -i "$SOURCEPOINT_DB_CONTAINER" pg_restore --list < "$destination" >/dev/null
trap - EXIT
echo "Verified SourcePoint database backup: $(basename "$destination")"
