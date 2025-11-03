#!/usr/bin/env bash
set -euo pipefail

NAME="${1:-}"
if [ -z "$NAME" ]; then
  echo "Usage: scripts/named-code-restore.sh <snapshot-name>"
  exit 1
fi

FILE="snapshots/code/${NAME}.zip"
[ -f "$FILE" ] || { echo "Snapshot not found: $FILE"; exit 1; }

# Backup current app directory into ./backup (git-ignored)
mkdir -p backup
ts="$(date +%Y%m%d_%H%M%S)"

# Preserve existing node_modules to avoid full reinstall
NODE_MODULES_CACHE="backup/node_modules.$ts/strapi-v4-test"
if [ -d "app/strapi-v4-test/node_modules" ]; then
  mkdir -p "$NODE_MODULES_CACHE"
  mv "app/strapi-v4-test/node_modules" "$NODE_MODULES_CACHE/"
fi

if [ -d "app" ]; then
  mv app "backup/app.$ts"
fi

# Restore by replacing the entire app directory
mkdir -p app
unzip -q "$FILE" -d app

# Restore preserved node_modules if present
if [ -d "$NODE_MODULES_CACHE/node_modules" ] && [ -d "app/strapi-v4-test" ] && [ ! -d "app/strapi-v4-test/node_modules" ]; then
  mv "$NODE_MODULES_CACHE/node_modules" "app/strapi-v4-test/"
fi

echo "Restored code snapshot from $FILE"
