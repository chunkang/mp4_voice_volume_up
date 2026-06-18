#!/usr/bin/env bash
#
# Author: Chun Kang <kurapa@kurapa.com>
#
set -euo pipefail

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
SRC="$SCRIPT_DIR/mp4_voice_volume_up.sh"
BIN_DIR="$HOME/bin"
DEST="$BIN_DIR/mp4_voice_volume_up"

if [ ! -f "$SRC" ]; then
    echo "Error: $SRC not found" >&2
    exit 1
fi

mkdir -p "$BIN_DIR"
cp "$SRC" "$DEST"
chmod +x "$DEST"

echo "Installed: $DEST"

case ":$PATH:" in
    *":$BIN_DIR:"*) ;;
    *)
        echo ""
        echo "Note: $BIN_DIR is not on your PATH."
        echo "Add this to your shell rc (e.g. ~/.zshrc):"
        echo "  export PATH=\"\$HOME/bin:\$PATH\""
        ;;
esac
