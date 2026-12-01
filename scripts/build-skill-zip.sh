#!/usr/bin/env bash
# Package the build-strategy skill for upload to the Claude app
# (Settings > Capabilities > Skills). The zip holds the skill folder
# at its top level: build-strategy/SKILL.md plus its reference files.
# The source is the plugin's skill, so both stay in step.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
src="$root/plugins/pointset/skills/build-strategy"
out="$root/dist/pointset-build-strategy.zip"
mkdir -p "$root/dist"
python3 - "$src" "$out" <<'PY'
import os, sys, zipfile
src, out = sys.argv[1], sys.argv[2]
folder = os.path.basename(src)
files = sorted(
    os.path.join(d, f)
    for d, _, fs in os.walk(src)
    for f in fs
    if not f.startswith(".")
)
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for path in files:
        arc = os.path.join(folder, os.path.relpath(path, src))
        info = zipfile.ZipInfo(arc, date_time=(2026, 1, 1, 0, 0, 0))
        info.compress_type = zipfile.ZIP_DEFLATED
        info.external_attr = 0o644 << 16
        with open(path, "rb") as fh:
            z.writestr(info, fh.read())
print(f"wrote {os.path.relpath(out)} ({len(files)} files)")
PY
