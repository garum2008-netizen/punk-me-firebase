#!/usr/bin/env bash
# Autoplay quest in the PUNK ME Studio window only (never KidsAndGrow).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
EVID="${PUNKME_EVIDENCE_DIR:-$HOME/Library/Application Support/Cursor/AgentStores/cursor_agent_stores/bc-208b5903-60b2-5aba-b0aa-54165df68af2/files/artifacts/roblox-port-t1780u}"
mkdir -p "$EVID/play-captures" "$EVID/side-by-side" "$EVID/original-art"

ART_SRC="/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/art"
for f in 03-house13.png 04-street-razor.png 02-pumpkingrad-skyline.png 06-climax.png; do
  cp "$ART_SRC/$f" "$EVID/original-art/" 2>/dev/null || true
done

cd "$ROOT"
rojo build -o build/PunkMeAngel_Ep1.rbxlx
cp build/PunkMeAngel_Ep1.rbxlx release/PunkMeAngel_Ep1_port.rbxlx
shasum -a 256 release/PunkMeAngel_Ep1_port.rbxlx | tee "$EVID/sha256_port.txt"

PLACE="$ROOT/release/PunkMeAngel_Ep1_port.rbxlx"
osascript -e 'set volume output volume 0' 2>/dev/null || true

osascript <<APPLESCRIPT
tell application "RobloxStudio" to activate
delay 0.5
tell application "RobloxStudio"
  open POSIX file "$PLACE"
end tell
delay 14
tell application "System Events"
  tell process "RobloxStudio"
    set frontmost to true
    try
      click menu item "PunkMeAngel_Ep1_port.rbxlx" of menu 1 of menu bar item "Window" of menu bar 1
    on error
      try
        click menu item 1 of menu 1 of menu bar item "Window" of menu bar 1 whose name contains "PunkMeAngel"
      end try
    end try
    delay 1
    key code 96
  end tell
end tell
APPLESCRIPT

sleep 6
WIN_ID="$(osascript -e 'tell application "System Events" to tell process "RobloxStudio" to get id of front window' 2>/dev/null || true)"
LOG_DIR="$HOME/Library/Logs/Roblox"
LATEST_LOG="$(ls -t "$LOG_DIR"/*Studio*_last.log 2>/dev/null | head -1 || true)"
if [[ -n "$LATEST_LOG" ]]; then
  cp "$LATEST_LOG" "$EVID/studio_output_last.log"
  grep -i "PunkMePlaytest\|Output\|Error.*Script" "$LATEST_LOG" | tail -200 > "$EVID/studio_output_grep.txt" || true
fi

rm -f "$EVID/play-captures"/*.png
for i in $(seq -w 2 25); do
  sleep 3
  if [[ -n "$WIN_ID" ]]; then
    screencapture -x -l"$WIN_ID" "$EVID/play-captures/${i}-play.png" 2>/dev/null || \
      screencapture -x "$EVID/play-captures/${i}-play.png"
  else
    screencapture -x "$EVID/play-captures/${i}-play.png"
  fi
done

osascript -e 'tell application "System Events" to tell process "RobloxStudio" to key code 96' 2>/dev/null || true
sleep 2
if [[ -n "$WIN_ID" ]]; then
  screencapture -x -l"$WIN_ID" "$EVID/play-captures/26-stop.png" 2>/dev/null || true
fi

cp "$EVID/original-art/03-house13.png" "$EVID/side-by-side/01-original-house13.png" 2>/dev/null || true
cp "$EVID/play-captures/05-play.png" "$EVID/side-by-side/01-roblox-house13-candidate.png" 2>/dev/null || true
cp "$EVID/original-art/04-street-razor.png" "$EVID/side-by-side/02-original-street-razor.png" 2>/dev/null || true
cp "$EVID/play-captures/09-play.png" "$EVID/side-by-side/02-roblox-street-candidate.png" 2>/dev/null || true

echo "Done. MCP status: not wired in this agent session (Studio shows MCP off until owner enables Quick connect for Cursor)."