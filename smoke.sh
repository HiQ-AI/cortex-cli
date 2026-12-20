#!/bin/sh
set -eu
cd "$(dirname "$0")"
export PATH=/usr/bin:/bin
unset CORTEX_MANIFEST
list=$(./cortex install)
printf '%s\n' "$list" | grep -q '^tinker '
printf '%s\n' "$list" | grep -q '^handler '
printf '%s\n' "$list" | grep -q '^comms '
printf '%s\n' "$list" | grep -q '^merc '
export CORTEX_MANIFEST="$PWD/manifest.json"
./cortex doctor '@sales' >/dev/null
if ./cortex install '@unknown' 2>/dev/null; then exit 1; fi
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
printf '{"tools":{"bare":{"commands":["bare"]}},"roles":{}}\n' > "$tmp"
if CORTEX_MANIFEST="$tmp" ./cortex install bare 2>/dev/null; then exit 1; fi
