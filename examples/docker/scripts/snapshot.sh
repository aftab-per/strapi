#!/usr/bin/env bash
set -euo pipefail
DB_CLIENT="${DB_CLIENT:-sqlite}"
STAMP="$(date +%Y-%m-%d_%H-%M-%S)"
mkdir -p snapshots/sqlite snapshots/postgres snapshots/mariadb

case "$DB_CLIENT" in
  sqlite)
    # auto-detect nested Strapi app under app/*
    APP_DIR=$(ls -d app/*/ 2>/dev/null | head -n1)
    APP_DIR=${APP_DIR%/}
    if [ -z "$APP_DIR" ]; then APP_DIR="app"; fi
    SRC="$APP_DIR/${SQLITE_FILENAME:-.tmp/data.db}"
    [ -f "$SRC" ] || { echo "SQLite DB not found at $SRC"; exit 1; }
    cp "$SRC" "snapshots/sqlite/${STAMP}.db"
    echo "Saved SQLite snapshot -> snapshots/sqlite/${STAMP}.db" ;;
  postgres)
    docker compose exec -T postgres pg_dump -U "${DATABASE_USERNAME:-strapi}" "${DATABASE_NAME:-strapi}" | \
      gzip > "snapshots/postgres/${STAMP}.sql.gz"
    echo "Saved Postgres snapshot -> snapshots/postgres/${STAMP}.sql.gz" ;;
  mysql|mariadb)
    docker compose exec -T mariadb mysqldump -u"${DATABASE_USERNAME:-strapi}" -p"${DATABASE_PASSWORD:-strapi}" \
      "${DATABASE_NAME:-strapi}" | gzip > "snapshots/mariadb/${STAMP}.sql.gz"
    echo "Saved MariaDB snapshot -> snapshots/mariadb/${STAMP}.sql.gz" ;;
  *) echo "Unknown DB_CLIENT: $DB_CLIENT"; exit 1 ;;

esac
