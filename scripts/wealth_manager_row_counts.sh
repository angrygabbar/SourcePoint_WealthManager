#!/usr/bin/env bash
set -Eeuo pipefail

script_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$script_dir/lib/sourcepoint_db.sh"
sourcepoint_db_settings
docker exec "$SOURCEPOINT_DB_CONTAINER" psql -X -qAt \
  -U "$SOURCEPOINT_DB_USER" -d "$SOURCEPOINT_DB_NAME" -c \
  "SELECT 'goals=' || count(*) FROM goals
   UNION ALL SELECT 'investments=' || count(*) FROM investments
   UNION ALL SELECT 'loans=' || count(*) FROM loans
   UNION ALL SELECT 'monthly_budgets=' || count(*) FROM monthly_budgets
   UNION ALL SELECT 'monthly_finance=' || count(*) FROM monthly_finance
   UNION ALL SELECT 'reports=' || count(*) FROM reports
   UNION ALL SELECT 'users=' || count(*) FROM users
   ORDER BY 1"
