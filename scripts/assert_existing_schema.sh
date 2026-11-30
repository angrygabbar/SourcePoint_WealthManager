#!/usr/bin/env bash
set -Eeuo pipefail

db_container="${SOURCEPOINT_DB_CONTAINER:-sourcepoint_db_dev}"
db_user="$(docker exec "$db_container" sh -c 'printf "%s" "$POSTGRES_USER"')"
db_name="$(docker exec "$db_container" sh -c 'printf "%s" "$POSTGRES_DB"')"
if [[ -z "$db_user" || -z "$db_name" ]]; then
  echo "Could not determine the SourcePoint database name and user." >&2
  exit 2
fi

version_four="$(docker exec "$db_container" psql -X -qAt -U "$db_user" -d "$db_name" \
  -c "SELECT EXISTS (SELECT 1 FROM flyway_schema_history WHERE version = '4' AND success = true)")"
if [[ "$version_four" != "t" ]]; then
  echo "Expected Wealth Manager Flyway migration V4 to be successful before deployment." >&2
  exit 2
fi
echo "Existing Wealth Manager schema V4 is present; deployment will not introduce a schema migration."
