#!/bin/sh
set -eu
cd "$(dirname "$0")"
export PATH=/usr/bin:/bin
unset CORTEX_MANIFEST VERSION
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export CLAUDE_CONFIG_DIR="$work/config"
[ "$(./cortex version)" = 1.0.1 ]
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
printf '%s\n' "$list" | grep -q '^comms '
printf '%s\n' "$list" | grep -q '^merc '
python3 -I -c '
import json, sys
with open("manifest.json", encoding="utf-8") as f:
    m = json.load(f)
assert "gtm" not in m["tools"], "internal tool gtm must not be in public manifest"
assert "sales" not in m["roles"], "internal role sales must not be in public manifest"
for name, spec in m["tools"].items():
    inst = spec.get("installer", "")
    assert not inst.endswith((".sh", ".ps1")), f"installer for {name} must not end with .sh or .ps1: {inst}"
'
export CORTEX_MANIFEST="$PWD/manifest.json"
for role in @dev @general @data; do
    ./cortex doctor "$role" >/dev/null
done
if ./cortex install '@unknown' 2>/dev/null; then exit 1; fi
tmp=$work/bare.json
printf '{"tools":{"bare":{"commands":["bare"]}},"roles":{}}\n' > "$tmp"
if CORTEX_MANIFEST="$tmp" ./cortex install bare 2>/dev/null; then exit 1; fi
mkdir -p "$work/bin"
cat > "$work/bin/comms" <<'EOF'
#!/bin/sh
[ "${1-}" = status ] && exit "${FAKE_COMMS_RC:-0}"
exit 2
EOF
cat > "$work/bin/merc" <<'EOF'
#!/bin/sh
[ "${1-}" = version ] && { printf 'v0.1.1\n'; exit 0; }
exit 2
EOF
chmod +x "$work/bin/comms" "$work/bin/merc"
doc_ok=$(PATH="$work/bin:$PATH" ./cortex doctor comms merc)
printf '%s\n' "$doc_ok" | grep -q '^comms	yes	local (daemon running)	-$'
printf '%s\n' "$doc_ok" | grep -q '^merc	yes	local (v0.1.1)	-$'
if doc_down=$(PATH="$work/bin:$PATH" FAKE_COMMS_RC=1 ./cortex doctor comms); then exit 1; fi
printf '%s\n' "$doc_down" | grep -q '^comms	yes	local (daemon down)	comms status$'
