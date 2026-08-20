#!/usr/bin/env bash
set -euo pipefail

log() {
    printf '%s\n' "$1"
}

die() {
    log "$1"
    exit "$2"
}

if [[ "$#" -ne 1 ]]; then
    die "Usage: $0 <log_directory>" 2
fi

directory="$1"

if [[ ! -d "$directory" || ! -r "$directory" ]]; then
    die "Error: directory does not exist or is not readable" 3
fi

scanned=0
flagged=0

shopt -s nullglob
for file in "$directory"/*.log; do
    ((scanned += 1))
error_count=$(grep -c 'ERROR' "$file" || true)
    filename=$(basename "$file" )
    log "$filename: $error_count errors"
    if (( error_count > 10 )); then
    mkdir -p "$directory/review"
    cp "$file" "$directory/review/"
    ((flagged +=1))
    fi
done

log "Scanned: $scanned files"
log "flagged: $flagged files"

if (( flagged > 0 )); then
    exit 1
fi

exit 0
