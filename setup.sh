#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_ROOT"

echo "=== DEVA Marketplace CI/Setup ==="

if [ -n "${DATABASE_URL:-}" ] && command -v pg_isready >/dev/null 2>&1; then
  echo "Waiting for PostgreSQL on 127.0.0.1:5432..."
  for _ in $(seq 1 30); do
    if pg_isready -h 127.0.0.1 -p 5432 -U postgres >/dev/null 2>&1; then
      echo "PostgreSQL is ready."
      break
    fi
    sleep 1
  done

  if command -v psql >/dev/null 2>&1 && [ -f "$REPO_ROOT/database/schema.sql" ]; then
    echo "Applying database/schema.sql..."
    PGPASSWORD="${PGPASSWORD:-password}" psql -h 127.0.0.1 -p 5432 -U postgres -d marketplace -f "$REPO_ROOT/database/schema.sql"
  fi
fi

cd "$REPO_ROOT/backend"
echo "Installing backend dependencies..."
npm ci

echo "Checking Node syntax..."
node --check src/server.js
for f in src/*.js src/routes/*.js src/middleware/*.js; do
  [ -f "$f" ] && node --check "$f"
done

echo "Running tests..."
npm test --if-present

echo "=== Setup complete ==="
