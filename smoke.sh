#!/bin/sh
set -eu
cd "$(dirname "$0")"
export PATH=/usr/bin:/bin
unset CORTEX_MANIFEST VERSION
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export CLAUDE_CONFIG_DIR="$work/config"
[ "$(./cortex version)" = 1.0.0 ]
./cortex skill install
src=skills/cortex/SKILL.md
if [ ! -f "$src" ]; then src=cortex-skill.md; fi
cmp "$src" "$CLAUDE_CONFIG_DIR/skills/cortex/SKILL.md"
./cortex skill install "$work/custom"
cmp "$src" "$work/custom/SKILL.md"
printf 'custom\n' > "$work/custom/SKILL.md"
./cortex skill install "$work/custom"
[ "$(cat "$work/custom/SKILL.md")" = custom ]
list=$(./cortex install)
printf '%s\n' "$list" | grep -q '^tinker '
printf '%s\n' "$list" | grep -q '^handler '
printf '%s\n' "$list" | grep -q '^comms '
printf '%s\n' "$list" | grep -q '^merc '
export CORTEX_MANIFEST="$PWD/manifest.json"
for role in @dev @general @sales @data; do
    ./cortex doctor "$role" >/dev/null
done
if ./cortex install '@unknown' 2>/dev/null; then exit 1; fi
tmp=$work/bare.json
printf '{"tools":{"bare":{"commands":["bare"]}},"roles":{}}\n' > "$tmp"
if CORTEX_MANIFEST="$tmp" ./cortex install bare 2>/dev/null; then exit 1; fi
