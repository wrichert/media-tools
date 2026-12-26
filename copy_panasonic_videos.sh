#!/usr/bin/env bash
#
# Copy Panasonic AVCHD .mts clips from an SD card into the current directory,
# naming each copy with the source file's modification timestamp.

set -u
shopt -s nullglob

SD=${1:-/media/CAM_SD/PRIVATE/AVCHD/BDMV/STREAM/}
PREFIX=${2:-Familie_}

if [[ ! -d "$SD" ]]; then
    echo "Error: SD directory not found: $SD" >&2
    exit 1
fi

echo "Reading from $SD"

found=0
for file in "$SD"/*; do
    [[ -f "$file" ]] || continue
    found=1
    destination="${PREFIX}$(date -r "$file" +%F_%H-%M-%S).mts"
    cp -via -- "$file" "$destination"
done

if ((found == 0)); then
    echo "Warning: no files found in '$SD'" >&2
fi

du -hs "$SD" .
