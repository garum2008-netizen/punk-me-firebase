#!/usr/bin/env bash
# DEPRECATED for agents (owner 22:29): uses `open -n` — ban risk. Use ONE existing Studio window.
# Punk Me Angel playtest in a dedicated Studio instance (does not close KidsAndGrow).
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
EVID="${PUNKME_EVIDENCE_DIR:-$HOME/Library/Application Support/Cursor/AgentStores/cursor_agent_stores/bc-208b5903-60b2-5aba-b0aa-54165df68af2/files/artifacts/roblox-port-t1780u}"
mkdir -p "$EVID/play-captures" "$EVID/side-by-side" "$EVID/original-art"
PLACE="$ROOT/release/PunkMeAngel_Ep1_port.rbxlx"

cd "$ROOT"
rojo build -o build/PunkMeAngel_Ep1.rbxlx
STAMP="$(date +%Y%m%d-%H%M%S)"
mkdir -p release/backup
cp -f release/PunkMeAngel_Ep1_port.rbxlx "release/backup/PunkMeAngel_Ep1_port.${STAMP}.rbxlx" 2>/dev/null || true
cp build/PunkMeAngel_Ep1.rbxlx "release/PunkMeAngel_Ep1_port.${STAMP}.rbxlx"
cp build/PunkMeAngel_Ep1.rbxlx release/PunkMeAngel_Ep1_port.rbxlx
shasum -a 256 release/PunkMeAngel_Ep1_port.rbxlx | tee "$EVID/sha256_port.txt"

osascript -e 'set volume output volume 0' 2>/dev/null || true

NEW_PID="${PUNKME_STUDIO_PID:-}"
OPEN_PLACE="${PUNKME_OPEN_PLACE:-$PLACE}"

if [[ -z "$NEW_PID" ]]; then
  BEFORE_PIDS=()
  while IFS= read -r _pid; do BEFORE_PIDS+=("$_pid"); done < <(pgrep -x RobloxStudio 2>/dev/null || true)
  open -n -a "/Applications/RobloxStudio.app" "$OPEN_PLACE"
  sleep 18
  for _ in {1..30}; do
    for pid in $(pgrep -x RobloxStudio 2>/dev/null || true); do
      skip=false
      for b in "${BEFORE_PIDS[@]:-}"; do
        if [[ "$pid" == "$b" ]]; then skip=true; break; fi
      done
      if ! $skip; then NEW_PID="$pid"; break; fi
    done
    if [[ -n "$NEW_PID" ]]; then break; fi
    sleep 1
  done
  NEW_PID="${NEW_PID:-$(pgrep -n -x RobloxStudio 2>/dev/null || true)}"
fi

for pid in $(pgrep -x RobloxStudio 2>/dev/null || true); do
  if lsof -p "$pid" 2>/dev/null | grep -qF "$OPEN_PLACE"; then
    NEW_PID="$pid"
    break
  fi
done

if [[ -z "$NEW_PID" ]]; then
  echo "ERROR: could not find new RobloxStudio PID" >&2
  exit 1
fi

echo "Punk Me Studio PID=$NEW_PID"

focus_punk() {
  osascript <<APPLESCRIPT
tell application "RobloxStudio" to activate
tell application "System Events"
  set frontmost of (first process whose unix id is $NEW_PID) to true
end tell
APPLESCRIPT
  sleep 0.4
}

focus_punk
focus_punk

WIN_META="$(osascript <<APPLESCRIPT
tell application "System Events"
  tell (first process whose unix id is $NEW_PID)
    set frontmost to true
    set {px, py} to position of front window
    set {ww, wh} to size of front window
    set cx to round (px + (ww * 0.42))
    set cy to round (py + (wh * 0.5))
    return (round px) & "," & (round py) & "," & (round ww) & "," & (round wh) & ";" & cx & "," & cy
  end tell
end tell
APPLESCRIPT
)" || WIN_META=""

WIN_REGION="${WIN_META%;*}"
CLICK="${WIN_META#*;}"
CLICK="${CLICK// /}"

WIN_ID="$(osascript <<APPLESCRIPT
set targetPid to $NEW_PID
tell application "System Events"
  repeat with p in (every process whose unix id is targetPid)
    set frontmost of p to true
    try
      return id of front window of p as text
    on error
      return ""
    end try
  end repeat
end tell
APPLESCRIPT
)" || WIN_ID=""

if [[ -z "$WIN_REGION" ]]; then
  echo "WARN: no window bounds; captures may be wrong" >&2
fi

if [[ -n "$CLICK" ]] && [[ "$CLICK" =~ ^[0-9]+,[0-9]+$ ]] && command -v /opt/homebrew/bin/cliclick >/dev/null; then
  /opt/homebrew/bin/cliclick c:"$CLICK" || true
  sleep 0.4
fi

focus_punk
osascript <<APPLESCRIPT
tell application "System Events"
  tell (first process whose unix id is $NEW_PID)
    set frontmost to true
    key code 96
  end tell
end tell
APPLESCRIPT

sleep 90

LOG_DIR="$HOME/Library/Logs/Roblox"
LATEST_LOG="$(ls -t "$LOG_DIR"/*Studio*_last.log 2>/dev/null | head -1 || true)"
if [[ -n "$LATEST_LOG" ]]; then
  cp "$LATEST_LOG" "$EVID/studio_output_last.log"
  rg -i "PunkMePlaytest|Output|Error.*Script|WorldBuilder" "$LATEST_LOG" 2>/dev/null | tail -150 > "$EVID/studio_output_grep.txt" || true
fi

capture() {
  local out="$1"
  focus_punk
  if [[ -n "$WIN_ID" ]]; then
    screencapture -x -l"$WIN_ID" "$out" 2>/dev/null && return
  fi
  if [[ -n "$WIN_REGION" ]] && [[ "$WIN_REGION" =~ ^[0-9]+,[0-9]+,[0-9]+,[0-9]+$ ]]; then
    screencapture -x -R"$WIN_REGION" "$out" 2>/dev/null && return
  fi
  if [[ -n "${PUNKME_CAPTURE_REGION:-}" ]]; then
    screencapture -x -R"$PUNKME_CAPTURE_REGION" "$out" 2>/dev/null && return
  fi
  echo "WARN: falling back to full-screen for $out" >&2
  screencapture -x "$out" || true
}

rm -f "$EVID/play-captures"/*.png
sleep 4
capture "$EVID/play-captures/02-cold-open.png"
sleep 6
capture "$EVID/play-captures/03-house13.png"
sleep 6
capture "$EVID/play-captures/04-street-razor.png"
sleep 6
capture "$EVID/play-captures/05-spark-plaza.png"
sleep 6
capture "$EVID/play-captures/06-cemetery.png"
sleep 6
capture "$EVID/play-captures/07-companion-stall.png"
sleep 6
capture "$EVID/play-captures/08-finale-twist.png"
sleep 6
capture "$EVID/play-captures/09-play-end-state.png"

focus_punk
osascript -e "tell application \"System Events\" to tell (first process whose unix id is $NEW_PID) to key code 96" 2>/dev/null || true
sleep 2
echo "Punk Me Play session stopped (Studio window kept open; Kids instances untouched)"

ART_SRC="/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/art"
cp "$ART_SRC/03-house13.png" "$EVID/side-by-side/01-original-house13.png" 2>/dev/null || true
cp "$EVID/play-captures/03-house13.png" "$EVID/side-by-side/01-roblox-house13-play.png" 2>/dev/null || true

echo "Done PID=$NEW_PID WIN_ID=$WIN_ID (Kids instances untouched)"