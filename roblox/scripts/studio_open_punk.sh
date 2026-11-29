#!/usr/bin/env bash
# Open Punk Me Angel in a dedicated Studio window (do not touch KidsAndGrow_Ep1.rbxlx).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PLACE="${1:-$ROOT/release/PunkMeAngel_Ep1_port.rbxlx}"
if [[ ! -f "$PLACE" ]]; then
  PLACE="$ROOT/release/PunkMeAngel_Ep1.rbxlx"
fi
osascript -e 'set volume output volume 0' 2>/dev/null || true
open -n -a "/Applications/RobloxStudio.app" "$PLACE"
echo "Opened (new instance): $PLACE"