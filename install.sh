#!/bin/sh
set -eu
bin=$HOME/.local/bin
mkdir -p "$bin"
tmp=$(mktemp "$bin/cortex.XXXXXX")
trap 'rm -f "$tmp" "$tmp.json"' EXIT
curl -fsSL https://download.hiq.earth/assistant/cortex -o "$tmp"
curl -fsSL "${CORTEX_MANIFEST_URL:-https://download.hiq.earth/assistant/manifest.json}" -o "$tmp.json"
mv "$tmp.json" "$bin/cortex-manifest.json"
chmod 755 "$tmp"
mv "$tmp" "$bin/cortex"
printf 'Installed %s/cortex. Add %s to PATH.\n' "$bin" "$bin"
