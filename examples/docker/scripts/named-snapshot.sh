#!/usr/bin/env bash
set -euo pipefail

NAME="${1:-$(date +%Y-%m-%d_%H-%M-%S)}"
DB_CLIENT="${DB_CLIENT:-sqlite}"

mkdir -p snapshots/$DB_CLIENT

case "$DB_CLIENT" in
  sqlite)
    APP_DIR=$(ls -d app/*/ 2>/dev/null | head -n1)
    APP_DIR=${APP_DIR%/}
    if [ -z "$APP_DIR" ]; then APP_DIR="app"; fi
    SRC="$APP_DIR/${SQLITE_FILENAME:-.tmp/data.db}"
    [ -f "$SRC" ] || { echo "SQLite DB not found at $SRC"; exit 1; }
    DEST="snapshots/$DB_CLIENT/$NAME.db"
    cp "$SRC" "$DEST"
    echo "Saved $NAME snapshot -> $DEST" ;;
  postgres)
    DEST="snapshots/$DB_CLIENT/$NAME.sql.gz"
    DB_NAME="${DATABASE_NAME:-strapi}"
    DB_USER="${DATABASE_USERNAME:-strapi}"
    # Use --clean to include DROP statements, --if-exists to avoid errors if objects don't exist
    docker compose exec -T postgres pg_dump -U "$DB_USER" --clean --if-exists "$DB_NAME" | \
      gzip > "$DEST"
    echo "Saved $NAME snapshot -> $DEST" ;;
  mysql|mariadb)
    DEST="snapshots/$DB_CLIENT/$NAME.sql.gz"
    # Use mariadb-dump (MariaDB equivalent of mysqldump)
    docker compose exec -T mariadb mariadb-dump -u"${DATABASE_USERNAME:-strapi}" -p"${DATABASE_PASSWORD:-strapi}" \
      "${DATABASE_NAME:-strapi}" 2>/dev/null | gzip > "$DEST"
    echo "Saved $NAME snapshot -> $DEST" ;;
  *) echo "Unknown DB_CLIENT: $DB_CLIENT"; exit 1 ;;
esac
