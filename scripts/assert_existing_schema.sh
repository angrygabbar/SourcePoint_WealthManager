#!/usr/bin/env bash
set -Eeuo pipefail

script_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$script_dir/lib/sourcepoint_db.sh"
sourcepoint_db_settings

version_four="$(docker exec "$SOURCEPOINT_DB_CONTAINER" psql -X -qAt \
  -U "$SOURCEPOINT_DB_USER" -d "$SOURCEPOINT_DB_NAME" \
  -c "SELECT EXISTS (SELECT 1 FROM flyway_schema_history WHERE version = '4' AND success = true)")"
if [[ "$version_four" != "t" ]]; then
  echo "Expected Wealth Manager Flyway migration V4 to be successful before deployment." >&2
  exit 2
fi
echo "Existing Wealth Manager schema V4 is present; deployment will not introduce a schema migration."
