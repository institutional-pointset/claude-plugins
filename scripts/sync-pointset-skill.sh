#!/usr/bin/env bash
# Refresh the plugin's copy of the general pointset skill. The website repo owns the text
# (apps/developers/src/lib/agent-files.ts) and serves it at the address below, so the copy
# here is fetched, never edited by hand. Pass another address to copy from a preview.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
url="${1:-https://developers.pointset.tech/pointset-skill/SKILL.md}"
out="$root/plugins/pointset/skills/pointset/SKILL.md"
tmp="$(mktemp)"
curl -fsSL "$url" -o "$tmp"
# A page that is not the skill (an error page, a redirect) must not replace it.
head -n 2 "$tmp" | grep -qx 'name: pointset' || { echo "not the pointset skill: $url" >&2; exit 1; }
mkdir -p "$(dirname "$out")"
mv "$tmp" "$out"
echo "wrote ${out#"$root"/} from $url"
