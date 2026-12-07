#!/usr/bin/env bash
# Check that the stack is alive and the schema matches the expected set.
set -euo pipefail
cd "$(dirname "$0")/.."

fail() { echo "FAIL $*" >&2; exit 1; }

docker ps --filter name=supabase-db --format '{{.Names}} {{.Status}}' | grep -q healthy   || fail "контейнер supabase-db не healthy"

for s in conn jobs ui logs; do
  docker exec supabase-db psql -U postgres -tAc     "select 1 from pg_namespace where nspname='$s'" | grep -q 1     || fail "нет схемы $s"
done

echo "== migrations applied"
docker exec supabase-db psql -U postgres -tAc   "select key, value from public.schema_meta order by key" 2>/dev/null || true

curl -s -o /dev/null -w 'studio %{http_code}\n' http://127.0.0.1:8001/ | grep -q '200\|302'   || fail "Studio не отвечает на 127.0.0.1:8001"

echo "OK: стек поднят, схема на месте"
