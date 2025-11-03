#!/usr/bin/env bash
set -euo pipefail

NAME="${1:-}"
if [ -z "$NAME" ]; then
  NAME="$(date +%Y-%m-%d_%H-%M-%S)"
fi

mkdir -p snapshots/code
DEST="snapshots/code/${NAME}.zip"

# Build from git ls-files (respects .gitignore) and exclude deleted paths
if command -v git >/dev/null 2>&1 && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  TMP_DIR="$(mktemp -d)"
  LIST_ALL="$(mktemp)"
  LIST_EXISTING="$(mktemp)"
  git ls-files -z -co --exclude-standard -- app | tr '\0' '\n' > "$LIST_ALL"
  # Keep only files that currently exist on disk
  while IFS= read -r path; do
    [ -f "$path" ] && printf "%s\n" "$path" >> "$LIST_EXISTING"
  done < "$LIST_ALL"
  rsync -aR --files-from="$LIST_EXISTING" ./ "$TMP_DIR/"
  ( cd "$TMP_DIR/app" && zip -qr "$OLDPWD/$DEST" . )
  rm -rf "$TMP_DIR" "$LIST_ALL" "$LIST_EXISTING"
else
  (
    cd app
    zip -qr "../$DEST" . -x \
      "node_modules/*" "*/node_modules/*" "*/*/node_modules/*" \
      ".cache/*" "build/*" "dist/*" "*.log" ".DS_Store"
  )
fi

echo "Saved code snapshot -> $DEST"
