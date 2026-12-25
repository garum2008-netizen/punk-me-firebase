#!/usr/bin/env bash
# Open acceptance place in the ONE running Studio (no new instances), Play, UNCUT record.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PORT="$ROOT/release/PunkMeAngel_Ep1_acceptance.rbxlx"
ARTIFACT_DIR="${ARTIFACT_DIR:-$HOME/Library/Application Support/Cursor/AgentStores/cursor_agent_stores/bc-208b5903-60b2-5aba-b0aa-54165df68af2/files/artifacts}"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT_MP4="${ARTIFACT_DIR}/punk-me-ch1-acceptance-${STAMP}.mp4"
PLAY_SEC="${PLAY_SEC:-130}"
mkdir -p "$ARTIFACT_DIR"

PIDS=($(pgrep -x RobloxStudio 2>/dev/null || true))
if [[ ${#PIDS[@]} -ne 1 ]]; then
	echo "BLOCKED: need exactly 1 RobloxStudio, got ${#PIDS[@]}: ${PIDS[*]:-none}"
	exit 2
fi
PID="${PIDS[0]}"
echo "Studio PID=$PID (single window)"

osascript -e 'set volume output volume 0' 2>/dev/null || true

# Same process: open file without -n
open -a "RobloxStudio" "$PORT"
echo "Opened in existing Studio: $PORT"
sleep 25

osascript <<APPLESCRIPT
tell application "RobloxStudio" to activate
tell application "System Events"
  tell (first process whose unix id is $PID)
    set frontmost to true
    delay 1
    key code 96
  end tell
end tell
APPLESCRIPT
echo "Play (F5) sent"
sleep 2

WIN="$(osascript <<APPLESCRIPT
tell application "System Events"
  tell (first process whose unix id is $PID)
    set frontmost to true
    try
      set {px, py} to position of front window
      set {ww, wh} to size of front window
      return (round px) & "," & (round py) & "," & (round ww) & "," & (round wh)
    on error
      return ""
    end try
  end tell
end tell
APPLESCRIPT
)"
echo "Window: $WIN"

if command -v ffmpeg >/dev/null 2>&1; then
	if [[ -n "$WIN" && "$WIN" =~ ^[0-9]+,[0-9]+,[0-9]+,[0-9]+$ ]]; then
		IFS=, read -r PX PY WW WH <<< "$WIN"
		ffmpeg -y -f avfoundation -framerate 24 -pix_fmt yuv420p -i "0" -t "$PLAY_SEC" \
			-vf "crop=${WW}:${WH}:${PX}:${PY}" -an "$OUT_MP4" &
	else
		ffmpeg -y -f avfoundation -framerate 24 -pix_fmt yuv420p -i "0" -t "$PLAY_SEC" -an "$OUT_MP4" &
	fi
	REC=$!
else
	screencapture -v -k "$OUT_MP4" &
	REC=$!
fi
echo "Recording → $OUT_MP4 (pid $REC)"
sleep "$PLAY_SEC"
kill -INT "$REC" 2>/dev/null || true
wait "$REC" 2>/dev/null || true

osascript -e "tell application \"System Events\" to tell (first process whose unix id is $PID) to key code 96" 2>/dev/null || true

if [[ -f "$OUT_MP4" ]]; then
	cp -f "$OUT_MP4" "$ARTIFACT_DIR/punk-me-ch1-acceptance-latest.mp4"
	ls -lh "$OUT_MP4"
	echo "MP4=$OUT_MP4"
else
	echo "MP4="
	exit 4
fi