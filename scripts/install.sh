#!/usr/bin/env bash
# Start the self-hosted Supabase stack and apply every migration in order.
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ ! -f .env ]]; then
  echo "нет .env: скопируйте .env.example в .env и задайте POSTGRES_PASSWORD" >&2
  exit 2
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "docker compose недоступен" >&2
  exit 2
fi

echo "== stack up"
docker compose up -d

echo "== wait for postgres"
for _ in $(seq 1 60); do
  if docker exec supabase-db pg_isready -U postgres >/dev/null 2>&1; then break; fi
  sleep 2
done
docker exec supabase-db pg_isready -U postgres

echo "== migrations"
for f in $(ls sql/*.sql | sort -V); do
  echo "-- $f"
  docker exec -i supabase-db psql -v ON_ERROR_STOP=1 -U postgres -q < "$f"
done

echo "== done"
