#!/bin/sh
set -eu
bin=$HOME/.local/bin
mkdir -p "$bin"
tmp=$(mktemp "$bin/cortex.XXXXXX")
trap 'rm -f "$tmp" "$tmp.json" "$tmp.md"' EXIT
curl -fsSL https://download.hiq.earth/assistant/cortex -o "$tmp"
curl -fsSL "${CORTEX_MANIFEST_URL:-https://download.hiq.earth/assistant/manifest.json}" -o "$tmp.json"
curl -fsSL --max-time 30 "${CORTEX_SKILL_URL:-https://download.hiq.earth/assistant/cortex-skill.md}" -o "$tmp.md"
[ -s "$tmp.md" ] || { printf 'Empty Cortex skill download\n' >&2; exit 1; }
mkdir -p "$bin/skills/cortex"
mv "$tmp.md" "$bin/skills/cortex/SKILL.md"
mv "$tmp.json" "$bin/cortex-manifest.json"
chmod 755 "$tmp"
mv "$tmp" "$bin/cortex"
"$bin/cortex" skill install
printf 'Installed %s/cortex. Add %s to PATH.\n' "$bin" "$bin"
