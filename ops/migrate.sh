#!/usr/bin/env bash
# Apply the generated migrations (generated/migrations/*.sql, version order),
# then the hand-written db/*.sql, to a Supabase Postgres. The
# cornucopia-queries build script prepares every generated query against
# this schema, so the workers only compile against a migrated database.
#
# Usage: ops/migrate.sh
# Env:   DATABASE_URL (default postgres://postgres:postgres@localhost:5432/postgres)
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
db_url="${DATABASE_URL:-postgres://postgres:postgres@localhost:5432/postgres}"

count=0
while IFS= read -r file; do
  PGOPTIONS="-c client_min_messages=warning" psql "$db_url" -q -v ON_ERROR_STOP=1 -f "$file" >/dev/null
  count=$((count + 1))
done < <(ls "$root"/generated/migrations/*.sql | sort -V)
# Hand-written constraints the generator cannot express (db/*.sql).
for file in "$root"/db/*.sql; do
  PGOPTIONS="-c client_min_messages=warning" psql "$db_url" -q -v ON_ERROR_STOP=1 -f "$file" >/dev/null
  count=$((count + 1))
done
echo "applied $count migrations"
