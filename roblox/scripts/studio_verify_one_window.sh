#!/usr/bin/env bash
# Verify VISUAL in exactly one existing Studio (no open -n, no browser). Requires Screen Recording permission.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PLACE="$ROOT/release/PunkMeAngel_Ep1_acceptance.rbxlx"
ARTIFACT="${ARTIFACT_DIR:-$HOME/Library/Application Support/Cursor/AgentStores/cursor_agent_stores/bc-208b5903-60b2-5aba-b0aa-54165df68af2/files/artifacts}"
STAMP="$(date +%Y%m%d-%H%M%S)"
FRAME="$ARTIFACT/punk-me-ch1-frame-$STAMP.png"
MP4="$ARTIFACT/punk-me-ch1-acceptance-$STAMP.mp4"
PLAY_SEC="${PLAY_SEC:-130}"
mkdir -p "$ARTIFACT"

PIDS=($(pgrep -x RobloxStudio 2>/dev/null || true))
if [[ ${#PIDS[@]} -eq 0 ]]; then
	echo "BLOCKER: no RobloxStudio"
	exit 2
fi
PID="${PIDS[0]}"
for p in "${PIDS[@]}"; do
	pp=$(ps -o ppid= -p "$p" 2>/dev/null | tr -d ' ')
	for other in "${PIDS[@]}"; do
		if [[ "$pp" == "$other" ]]; then
			PID="$other"
			break 2
		fi
	done
done
if [[ ${#PIDS[@]} -gt 2 ]]; then
	echo "BLOCKER: too many RobloxStudio PIDs: ${PIDS[*]}"
	exit 2
fi
echo "Using Studio PID=$PID (count=${#PIDS[@]})"

osascript -e 'set volume output volume 0' 2>/dev/null || true
for p in "${PIDS[@]}"; do
	if [[ "$p" != "$PID" ]]; then
		echo "Closing extra Studio PID=$p (parent=$PID)"
		kill -TERM "$p" 2>/dev/null || true
	fi
done
sleep 1

if [[ "${PUNK_ME_SKIP_OPEN:-1}" == "1" ]]; then
	osascript -e 'tell application "RobloxStudio" to activate'
	echo "Using already-open place (default SKIP open; set PUNK_ME_SKIP_OPEN=0 to reload)"
	sleep 4
else
	osascript <<APPLESCRIPT
tell application "RobloxStudio"
  activate
  open POSIX file "$PLACE"
end tell
APPLESCRIPT
	echo "Reloaded place in existing Studio window"
	sleep 22
fi

focus() {
	osascript <<APPLESCRIPT
tell application "RobloxStudio" to activate
tell application "System Events"
  tell (first process whose unix id is $PID)
    set frontmost to true
  end tell
end tell
APPLESCRIPT
	sleep 0.4
}

focus
screencapture -v -k "$MP4" &
REC=$!
sleep 1
focus
osascript -e "tell application \"System Events\" to tell (first process whose unix id is $PID) to key code 96"
sleep 22
# Ensure Client test tab (not Server) before captures
osascript <<'APPLESCRIPT' 2>/dev/null || true
tell application "System Events"
  tell (first process whose name is "RobloxStudio")
    try
      click (first button of toolbar 1 of first window whose subrole is "AXStandardWindow" whose name contains "RobloxStudio" whose description contains "Client")
    end try
    try
      click (first radio button of toolbar 1 of first window whose name is "Client")
    end try
  end tell
end tell
APPLESCRIPT
sleep 6
focus
WINID=$(osascript -e "tell application \"System Events\" to tell (first process whose unix id is $PID) to id of front window" 2>/dev/null || true)
if [[ -n "$WINID" ]]; then
	screencapture -x -l"$WINID" "$FRAME"
else
	screencapture -x "$FRAME"
fi
echo "FRAME=$FRAME"
REF="${CH1_REFERENCE:-$ARTIFACT/ch1_street_reference_owner.jpg}"
if [[ -f "$REF" && -f "$FRAME" ]]; then
	python3 "$ROOT/scripts/compare_ch1_frame.py" "$REF" "$FRAME" || true
fi
SCENE_DIR="$ARTIFACT/ch1-scenes-${STAMP}"
mkdir -p "$SCENE_DIR"
scene_i=1
end=$((SECONDS + PLAY_SEC - 10))
while [[ $SECONDS -lt $end ]]; do
	sleep 8
	focus
	winid=$(osascript -e "tell application \"System Events\" to tell (first process whose unix id is $PID) to id of front window" 2>/dev/null || true)
	scene_out="$SCENE_DIR/$(printf '%02d' "$scene_i")-play.png"
	if [[ -n "$winid" ]]; then
		screencapture -x -l"$winid" "$scene_out"
	else
		screencapture -x "$scene_out"
	fi
	echo "SCENE=$scene_out"
	scene_i=$((scene_i + 1))
done
sleep 2
focus
osascript -e "tell application \"System Events\" to tell (first process whose unix id is $PID) to key code 96" 2>/dev/null || true
kill -INT "$REC" 2>/dev/null || true
wait "$REC" 2>/dev/null || true
if [[ -f "$MP4" ]]; then
	cp -f "$MP4" "$ARTIFACT/punk-me-ch1-acceptance-latest.mp4"
	echo "MP4=$MP4 ($(stat -f%z "$MP4" 2>/dev/null || echo 0) bytes)"
else
	echo "MP4="
	exit 3
fi