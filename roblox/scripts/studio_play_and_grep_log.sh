#!/usr/bin/env bash
# Run Play in existing Studio, then grep latest Roblox Studio log for PunkMe lines.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PLACE="$ROOT/release/PunkMeAngel_Ep1_acceptance.rbxlx"
LOGDIR="$HOME/Library/Logs/Roblox"
MARK="$(date +%s)"

PIDS=($(pgrep -x RobloxStudio 2>/dev/null || true))
[[ ${#PIDS[@]} -ge 1 ]] || { echo "BLOCKER: no Studio"; exit 2; }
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
# Close stray second Edit window (child instance), never open another.
for p in "${PIDS[@]}"; do
	if [[ "$p" != "$PID" ]]; then
		echo "Closing extra Studio PID=$p (parent=$PID)"
		kill -TERM "$p" 2>/dev/null || true
	fi
done
sleep 1

if [[ "${PUNK_ME_SKIP_OPEN:-}" == "1" ]]; then
	osascript -e 'tell application "RobloxStudio" to activate'
	echo "SKIP open (PUNK_ME_SKIP_OPEN=1); PID=$PID"
	sleep 2
else
	osascript <<APPLESCRIPT
tell application "RobloxStudio" to activate
tell application "RobloxStudio" to open POSIX file "$PLACE"
APPLESCRIPT
	sleep 18
fi

osascript -e "tell application \"System Events\" to tell (first process whose unix id is $PID) to key code 96"
sleep 35
osascript -e "tell application \"System Events\" to tell (first process whose unix id is $PID) to key code 96" 2>/dev/null || true

NEWEST=$(ls -t "$LOGDIR"/*Studio*_last.log 2>/dev/null | head -1)
echo "LOG=$NEWEST"
grep -E 'PunkMeClient|PunkMeDiag|prebuilt|Ch1 scene|World parts visible|PunkMeClientPartCount' "$NEWEST" 2>/dev/null | tail -40
echo "--- mark=$MARK"