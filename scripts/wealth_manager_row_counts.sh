#!/usr/bin/env bash
set -Eeuo pipefail

db_container="${SOURCEPOINT_DB_CONTAINER:-sourcepoint_db_dev}"
db_user="$(docker exec "$db_container" sh -c 'printf "%s" "$POSTGRES_USER"')"
db_name="$(docker exec "$db_container" sh -c 'printf "%s" "$POSTGRES_DB"')"
docker exec "$db_container" psql -X -qAt -U "$db_user" -d "$db_name" -c \
  "SELECT 'goals=' || count(*) FROM goals
   UNION ALL SELECT 'investments=' || count(*) FROM investments
   UNION ALL SELECT 'loans=' || count(*) FROM loans
   UNION ALL SELECT 'monthly_budgets=' || count(*) FROM monthly_budgets
   UNION ALL SELECT 'monthly_finance=' || count(*) FROM monthly_finance
   UNION ALL SELECT 'reports=' || count(*) FROM reports
   UNION ALL SELECT 'users=' || count(*) FROM users
   ORDER BY 1"
