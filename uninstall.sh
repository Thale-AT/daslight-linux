#!/usr/bin/env bash
# Removes everything install.sh created.
# WARNING: deletes the Wine prefix including "Documents/Daslight 5" inside it (back up your shows first!).
set -euo pipefail
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
PREFIX="${DASLIGHT_PREFIX:-$DATA/wineprefixes/daslight5}"
BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"

echo "This will delete:"
echo "  $PREFIX"
echo "  $(dirname "$PREFIX")/daslight5-logs"
echo "  $BIN_DIR/daslight5"
echo "  $DATA/applications/daslight5.desktop"
echo "  $DATA/icons/hicolor/256x256/apps/daslight5.png"
if [ "${1:-}" != "-y" ]; then
    read -r -p "Continue? [y/N] " ok
    case "$ok" in y|Y|yes|YES) ;; *) echo "Aborted."; exit 1;; esac
fi

[ -d "$PREFIX" ] && WINEPREFIX="$PREFIX" wineserver -k 2>/dev/null || true
rm -rf "$PREFIX" "$(dirname "$PREFIX")/daslight5-logs"
rm -f "$BIN_DIR/daslight5" "$DATA/applications/daslight5.desktop" "$DATA/icons/hicolor/256x256/apps/daslight5.png"
update-desktop-database "$DATA/applications" 2>/dev/null || true
echo "Removed."
