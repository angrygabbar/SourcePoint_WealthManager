#!/usr/bin/env bash

sourcepoint_db_settings() {
  SOURCEPOINT_DB_CONTAINER="${SOURCEPOINT_DB_CONTAINER:-sourcepoint_db_dev}"
  SOURCEPOINT_API_CONTAINER="${SOURCEPOINT_API_CONTAINER:-sourcepoint_wealth_manager_api}"

  if ! docker inspect "$SOURCEPOINT_DB_CONTAINER" >/dev/null 2>&1; then
    echo "SourcePoint database container is not available." >&2
    return 2
  fi
  if ! docker inspect "$SOURCEPOINT_API_CONTAINER" >/dev/null 2>&1; then
    echo "The existing Wealth Manager API container is not available." >&2
    return 2
  fi

  SOURCEPOINT_DB_USER="$(docker exec "$SOURCEPOINT_API_CONTAINER" sh -c 'printf "%s" "$SPRING_DATASOURCE_USERNAME"')"
  local jdbc_url
  jdbc_url="$(docker exec "$SOURCEPOINT_API_CONTAINER" sh -c 'printf "%s" "$SPRING_DATASOURCE_URL"')"
  case "$jdbc_url" in
    jdbc:postgresql://*/*) ;;
    *)
      echo "The current Wealth Manager API does not expose a supported JDBC URL." >&2
      return 2
      ;;
  esac
  SOURCEPOINT_DB_NAME="${jdbc_url#jdbc:postgresql://}"
  SOURCEPOINT_DB_NAME="${SOURCEPOINT_DB_NAME#*/}"
  SOURCEPOINT_DB_NAME="${SOURCEPOINT_DB_NAME%%\?*}"

  if [[ -z "$SOURCEPOINT_DB_USER" || ! "$SOURCEPOINT_DB_NAME" =~ ^[A-Za-z0-9_-]+$ ]]; then
    echo "Could not determine the SourcePoint database name and user." >&2
    return 2
  fi

  export SOURCEPOINT_DB_CONTAINER SOURCEPOINT_API_CONTAINER SOURCEPOINT_DB_USER SOURCEPOINT_DB_NAME
}
