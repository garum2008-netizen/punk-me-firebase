#!/usr/bin/env bash
# M1 acceptance UNCUT mp4 — SINGLE WINDOW ONLY (owner 22:29 CET).
# Never calls `open -n` or launches new Studio/Player/browser windows.
# Prereq: exactly one Roblox Studio already open with Punk Me; set PUNKME_STUDIO_PID if needed.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
PORT="${ROOT}/release/PunkMeAngel_Ep1_acceptance.rbxlx"
AGENT_ART="${HOME}/Library/Application Support/Cursor/AgentStores/cursor_agent_stores/bc-208b5903-60b2-5aba-b0aa-54165df68af2/files/artifacts"
ARTIFACT_DIR="${ARTIFACT_DIR:-$AGENT_ART}"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT_MP4="${ARTIFACT_DIR}/punk-me-ch1-acceptance-${STAMP}.mp4"
LOG="${ARTIFACT_DIR}/punk-me-acceptance-${STAMP}.log"
PLAY_SEC="${PLAY_SEC:-150}"

mkdir -p "$ARTIFACT_DIR"
: >"$LOG"
log() { echo "$1" | tee -a "$LOG"; }

log "[acceptance] emit + rojo build (acceptance attrs)…"
python3 scripts/emit_ch1_workspace.py
"$ROOT/.tools/bin/rojo" build default.acceptance.project.json -o "$PORT"
python3 scripts/verify_port_rbxlx.py "$PORT" | tee -a "$LOG"
log "[acceptance] place ready: $PORT (open via File→Open in your ONE Studio window — agent will not open Studio)"

STUDIO_PIDS=($(pgrep -x RobloxStudio 2>/dev/null || true))
COUNT=${#STUDIO_PIDS[@]}
if [[ "$COUNT" -eq 0 ]]; then
	log "[acceptance] BLOCKED: no Roblox Studio running — owner policy: do NOT auto-launch; open one window manually, then re-run."
	log "MP4="
	exit 2
fi
if [[ "$COUNT" -gt 1 ]]; then
	log "[acceptance] BLOCKED: $COUNT Studio processes (ban risk). Close extras until ONE remains; set PUNKME_STUDIO_PID=<pid>."
	log "MP4="
	exit 2
fi

NEW_PID="${PUNKME_STUDIO_PID:-${STUDIO_PIDS[0]}}"
log "[acceptance] reusing Studio PID=$NEW_PID (single window)"

if [[ "${PUNKME_ALLOW_RECORD:-}" != "1" ]]; then
	log "[acceptance] recording not started (set PUNKME_ALLOW_RECORD=1 after place is open in that window)."
	log "INSTRUCTIONS: File→Open $PORT → Play solo (F5). Acceptance attrs run DevPlaytest server-side."
	log "Then: screen record that same window (screencapture -v or macOS Record)."
	log "MP4="
	exit 0
fi

osascript -e 'set volume output volume 0' 2>/dev/null || true

focus_studio() {
	osascript <<APPLESCRIPT
tell application "RobloxStudio" to activate
tell application "System Events"
  set frontmost of (first process whose unix id is $NEW_PID) to true
end tell
APPLESCRIPT
	sleep 0.5
}

focus_studio
RECORD_PID=""
if command -v screencapture >/dev/null 2>&1; then
	screencapture -v -k "$OUT_MP4" &
	RECORD_PID=$!
	log "[acceptance] screencapture -v pid=$RECORD_PID → $OUT_MP4"
elif command -v ffmpeg >/dev/null 2>&1; then
	ffmpeg -y -f avfoundation -framerate 24 -i "0:none" -t "$((PLAY_SEC + 30))" "$OUT_MP4" &
	RECORD_PID=$!
	log "[acceptance] ffmpeg pid=$RECORD_PID → $OUT_MP4"
else
	log "[acceptance] BLOCKED: no screencapture/ffmpeg"
	exit 3
fi

sleep 2
focus_studio
osascript <<APPLESCRIPT
tell application "System Events"
  tell (first process whose unix id is $NEW_PID)
    set frontmost to true
    key code 96
  end tell
end tell
APPLESCRIPT

log "[acceptance] Play (F5) sent; waiting ${PLAY_SEC}s…"
sleep "$PLAY_SEC"

focus_studio
osascript -e "tell application \"System Events\" to tell (first process whose unix id is $NEW_PID) to key code 96" 2>/dev/null || true
sleep 2

if [[ -n "$RECORD_PID" ]] && kill -0 "$RECORD_PID" 2>/dev/null; then
	kill -INT "$RECORD_PID" 2>/dev/null || true
	wait "$RECORD_PID" 2>/dev/null || true
fi

if [[ -f "$OUT_MP4" ]]; then
	SZ=$(stat -f%z "$OUT_MP4" 2>/dev/null || echo 0)
	log "MP4=$OUT_MP4"
	log "MP4_BYTES=$SZ"
	cp -f "$OUT_MP4" "${ARTIFACT_DIR}/punk-me-ch1-acceptance-latest.mp4" 2>/dev/null || true
else
	log "MP4="
	exit 4
fi
log "[acceptance] done"