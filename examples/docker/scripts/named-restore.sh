#!/usr/bin/env bash
set -euo pipefail

NAME="${1:-}"

if [ -z "$NAME" ]; then
  echo "Usage: scripts/named-restore.sh <snapshot-name>"
  exit 1
fi

DB_CLIENT="${DB_CLIENT:-sqlite}"

case "$DB_CLIENT" in
  sqlite)
    APP_DIR=$(ls -d app/*/ 2>/dev/null | head -n1)
    APP_DIR=${APP_DIR%/}
    if [ -z "$APP_DIR" ]; then APP_DIR="app"; fi
    DEST="$APP_DIR/${SQLITE_FILENAME:-.tmp/data.db}"
    mkdir -p "$(dirname "$DEST")"
    SRC="snapshots/$DB_CLIENT/$NAME.db"
    [ -f "$SRC" ] || { echo "Snapshot not found: $SRC"; exit 1; }
    # Remove existing database
    rm -f "$DEST" "$DEST-wal" "$DEST-shm"
    # Copy snapshot
    cp "$SRC" "$DEST"
    echo "Restored $NAME snapshot from $SRC -> $DEST" ;;
  postgres)
    FILE="snapshots/$DB_CLIENT/$NAME.sql.gz"
    [ -f "$FILE" ] || { echo "Snapshot not found: $FILE"; exit 1; }
    # Drop and recreate the database
    docker compose exec -T postgres psql -U "${DATABASE_USERNAME:-strapi}" -d postgres -c "DROP DATABASE IF EXISTS ${DATABASE_NAME:-strapi};" > /dev/null 2>&1 || true
    docker compose exec -T postgres psql -U "${DATABASE_USERNAME:-strapi}" -d postgres -c "CREATE DATABASE ${DATABASE_NAME:-strapi};" > /dev/null 2>&1 || true
    # Restore from snapshot
    gzip -dc "$FILE" | docker compose exec -T postgres psql -U "${DATABASE_USERNAME:-strapi}" -d "${DATABASE_NAME:-strapi}" > /dev/null
    echo "Restored $NAME snapshot from $FILE" ;;
  mysql|mariadb)
    FILE="snapshots/$DB_CLIENT/$NAME.sql.gz"
    [ -f "$FILE" ] || { echo "Snapshot not found: $FILE"; exit 1; }
    # Drop and recreate the database using mariadb client
    docker compose exec -T mariadb mariadb -u"${DATABASE_USERNAME:-strapi}" -p"${DATABASE_PASSWORD:-strapi}" -e "DROP DATABASE IF EXISTS ${DATABASE_NAME:-strapi};" > /dev/null 2>&1 || true
    docker compose exec -T mariadb mariadb -u"${DATABASE_USERNAME:-strapi}" -p"${DATABASE_PASSWORD:-strapi}" -e "CREATE DATABASE ${DATABASE_NAME:-strapi};" > /dev/null 2>&1 || true
    # Restore from snapshot
    gzip -dc "$FILE" | docker compose exec -T mariadb mariadb -u"${DATABASE_USERNAME:-strapi}" -p"${DATABASE_PASSWORD:-strapi}" "${DATABASE_NAME:-strapi}" > /dev/null
    echo "Restored $NAME snapshot from $FILE" ;;
  *) echo "Unknown DB_CLIENT: $DB_CLIENT"; exit 1 ;;
esac
