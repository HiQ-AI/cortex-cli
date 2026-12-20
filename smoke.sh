#!/bin/sh
set -eu
cd "$(dirname "$0")"
export PATH=/usr/bin:/bin
unset CORTEX_MANIFEST
list=$(./cortex install)
printf '%s\n' "$list" | grep -q '^tinker '
export CORTEX_MANIFEST="$PWD/manifest.json"
./cortex doctor '@sales' >/dev/null
if ./cortex install '@unknown' 2>/dev/null; then exit 1; fi
if ./cortex install handler 2>/dev/null; then exit 1; fi
