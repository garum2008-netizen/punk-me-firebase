#!/usr/bin/env bash
# Bake World → Rojo build → verify → release port (single owner-run path).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LUNE="${ROOT}/.tools/bin/lune"
ROJO="${ROOT}/.tools/bin/rojo"
OUT="${ROOT}/release/PunkMeAngel_Ep1_port.rbxlx"

echo "[build_port] full static world bake (lune)…"
rm -rf "${ROOT}/src/Workspace"
mkdir -p "${ROOT}/src/Workspace"
"$LUNE" run scripts/bake_world.luau
python3 scripts/materialize_bake_json.py
python3 scripts/generate_plugin_bundle.py

echo "[build_port] rojo build…"
"$ROJO" build default.project.json -o "$OUT"

echo "[build_port] verify…"
python3 scripts/verify_port_rbxlx.py "$OUT"

shasum -a 256 "$OUT" | tee "${ROOT}/release/LATEST_PORT_SHA256.txt"
ls -lh "$OUT"
python3 - <<'PY'
import re, sys
from pathlib import Path
t = Path("release/PunkMeAngel_Ep1_port.rbxlx").read_text(encoding="utf-8", errors="replace")
for label, pat in [
    ("Part", r'<Item class="Part"'),
    ("MeshPart", r'<Item class="MeshPart"'),
    ("Model", r'<Item class="Model"'),
    ("SpawnLocation", r'<Item class="SpawnLocation"'),
]:
    print(f"  {label}: {len(re.findall(pat, t))}")
PY

echo "[build_port] OK → $OUT"