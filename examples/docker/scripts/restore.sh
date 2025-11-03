#!/usr/bin/env bash
set -euo pipefail
DB_CLIENT="${DB_CLIENT:-sqlite}"
FILE="${1:-}"
[ -n "$FILE" ] || { echo "Usage: scripts/restore.sh <snapshot-file>"; exit 1; }

case "$DB_CLIENT" in
  sqlite)
    # auto-detect nested Strapi app under app/*
    APP_DIR=$(ls -d app/*/ 2>/dev/null | head -n1)
    APP_DIR=${APP_DIR%/}
    if [ -z "$APP_DIR" ]; then APP_DIR="app"; fi
    DEST="$APP_DIR/${SQLITE_FILENAME:-.tmp/data.db}"
    mkdir -p "$(dirname "$DEST")"
    cp "$FILE" "$DEST"
    echo "Restored SQLite from $FILE -> $DEST" ;;
  postgres)
    gzip -dc "$FILE" | docker compose exec -T postgres psql -U "${DATABASE_USERNAME:-strapi}" -d "${DATABASE_NAME:-strapi}"
    echo "Restored Postgres from $FILE" ;;
  mysql|mariadb)
    gzip -dc "$FILE" | docker compose exec -T mariadb mysql -u"${DATABASE_USERNAME:-strapi}" -p"${DATABASE_PASSWORD:-strapi}" "${DATABASE_NAME:-strapi}"
    echo "Restored MariaDB from $FILE" ;;
  *) echo "Unknown DB_CLIENT: $DB_CLIENT"; exit 1 ;;

esac
