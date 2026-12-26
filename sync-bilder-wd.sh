#!/usr/bin/env bash
#
# Sync a photo directory to another location with rsync.
#
# Usage:
#   ./sync-bilder-wd.sh DEST
#   ./sync-bilder-wd.sh [SOURCE] DEST
#
# With one argument, SOURCE defaults to ~/Bilder/.

set -u

usage() {
    cat <<'EOF'
Usage: ./sync-bilder-wd.sh DEST
       ./sync-bilder-wd.sh [SOURCE] DEST

Syncs SOURCE (default: ~/Bilder/) to DEST with rsync.
EOF
}

if (($# == 1)); then
    SOURCE="$HOME/Bilder/"
    DEST="$1"
elif (($# == 2)); then
    SOURCE="$1"
    DEST="$2"
else
    usage >&2
    exit 2
fi

if ! command -v rsync >/dev/null 2>&1; then
    echo "Error: rsync is required but was not found in PATH." >&2
    exit 127
fi

SOURCE="${SOURCE%/}/"

if [[ ! -d "$SOURCE" ]]; then
    echo "Error: source directory not found: $SOURCE" >&2
    exit 1
fi

rsync -avuz "$SOURCE" "$DEST"
