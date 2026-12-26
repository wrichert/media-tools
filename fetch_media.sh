#!/usr/bin/env bash
#
# fetch_media.sh
#
# Organize photos and videos into date-based directories using ExifTool.
#
# Usage
# -----
#   ./fetch_media.sh [--dry-run] [PATH_OR_GLOB]...
#
# Examples
# --------
#   ./fetch_media.sh '/media/nikon/DCIM/*'
#   ./fetch_media.sh --dry-run '/media/nikon/DCIM/*'
#   ./fetch_media.sh /media/nikon/DCIM/100NIKON
#
# With no arguments, the script defaults to '/media/nikon/DCIM/*'.
# Each argument may be a directory or a glob pattern; multiple arguments
# and newline-separated patterns in a single argument are accepted.
#
# Requirements
# ------------
#   - bash
#   - exiftool (https://exiftool.org/)
#     macOS:         brew install exiftool
#     Debian/Ubuntu: sudo apt install libimage-exiftool-perl
#
# What it does
# ------------
# For each matching directory, files ending in mpg, mts, avi, jpg, jpeg, mov
# and mp4 are renamed into date-based subdirectories based on the CreateDate
# metadata field, falling back to FileModifyDate when CreateDate is missing.
# Companion files *.mp4.thm and *.mp4.tnl are treated as mp4 and jpg, and
# *.m4v files are treated as mp4.
#
# WARNING
# -------
# This script renames and moves your files IN PLACE. Back up your media before
# running it, and use --dry-run first to preview the exact exiftool commands
# that would run without changing any files.
#
# Options
# -------
#   -n, --dry-run   Print the exiftool commands instead of running them.
#                   Files are not moved, so commands for both CreateDate and
#                   FileModifyDate may be shown for the same files.
#   -h, --help      Show this help text and exit.
#
# License
# -------
# MIT License. See the LICENSE file in this repository.

set -u
shopt -s nullglob

DRY_RUN=0
STATUS=0
SOURCES=()
PATHS=()

usage() {
    awk 'NR <= 2 { next } /^#/ { sub(/^# ?/, ""); print; next } { exit }' "$0"
}

while (($# > 0)); do
    case "$1" in
        -n|--dry-run)
            DRY_RUN=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        --)
            shift
            while (($# > 0)); do
                SOURCES+=("$1")
                shift
            done
            ;;
        -*)
            echo "Error: unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
        *)
            SOURCES+=("$1")
            shift
            ;;
    esac
done

if ((${#SOURCES[@]} == 0)); then
    SOURCES=("/media/nikon/DCIM/*")
fi

if ((DRY_RUN == 0)) && ! command -v exiftool >/dev/null 2>&1; then
    echo "Error: exiftool is required but was not found in PATH." >&2
    echo "Install it from https://exiftool.org/ (macOS: brew install exiftool)." >&2
    exit 127
fi

add_matches() {
    local pattern="$1"
    local match
    local found=0

    while IFS= read -r match; do
        PATHS+=("$match")
        found=1
    done < <(compgen -G "$pattern")

    if ((found == 0)); then
        echo "Warning: no paths match '$pattern'" >&2
    fi
}

for source in "${SOURCES[@]}"; do
    while IFS= read -r pattern; do
        [[ -z "$pattern" ]] && continue
        add_matches "$pattern"
    done <<< "$source"
done

if ((${#PATHS[@]} == 0)); then
    exit 0
fi

run_exiftool() {
    if ((DRY_RUN == 1)); then
        printf 'exiftool'
        printf ' %q' "$@"
        printf '\n'
        return 0
    fi
    exiftool "$@"
}

process_files() {
    local method="$1"
    local output_suffix="$2"
    shift 2

    if (($# == 0)); then
        return 0
    fi

    local date_format="%Y-%m-%d/%Y-%m-%d_%H-%M-%S%%-c.${output_suffix}"

    if ! run_exiftool "-FileName<${method}" -d "$date_format" "$@"; then
        echo "Error: exiftool failed for files in '$CURRENT_PATH'" >&2
        STATUS=1
    fi
}

for CURRENT_PATH in "${PATHS[@]}"; do
    if [[ ! -d "$CURRENT_PATH" ]]; then
        echo "Skipping '$CURRENT_PATH' (not a directory)" >&2
        continue
    fi

    echo "Reading from $CURRENT_PATH"

    # First we try with creation date. If it does not exist, we try modification date.
    for method in CreateDate FileModifyDate; do
        for suffix in mpg mts avi jpg jpeg mov mp4; do
            UPPER_SUFFIX=$(printf '%s' "$suffix" | tr '[:lower:]' '[:upper:]')
            files=("$CURRENT_PATH"/*."$UPPER_SUFFIX" "$CURRENT_PATH"/*."$suffix")
            if ((${#files[@]})); then
                process_files "$method" "$suffix" "${files[@]}"
            fi
        done

        files=("$CURRENT_PATH"/*.mp4.thm)
        if ((${#files[@]})); then
            process_files "$method" "mp4" "${files[@]}"
        fi

        files=("$CURRENT_PATH"/*.mp4.tnl)
        if ((${#files[@]})); then
            process_files "$method" "jpg" "${files[@]}"
        fi

        files=("$CURRENT_PATH"/*.m4v)
        if ((${#files[@]})); then
            process_files "$method" "mp4" "${files[@]}"
        fi
    done
done

exit "$STATUS"
