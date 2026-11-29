#!/usr/bin/env bash
# Reload acceptance place in the one Studio window (quit + single relaunch, not a second instance).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PLACE="$ROOT/release/PunkMeAngel_Ep1_acceptance.rbxlx"
[[ -f "$PLACE" ]] || { echo "BLOCKER: missing $PLACE"; exit 2; }

if pgrep -x RobloxStudio >/dev/null; then
	osascript -e 'tell application "RobloxStudio" to quit saving no' 2>/dev/null || true
	for _ in $(seq 1 25); do
		pgrep -x RobloxStudio >/dev/null || break
		sleep 1
	done
	pgrep -x RobloxStudio >/dev/null && kill -9 "$(pgrep -x RobloxStudio)" && sleep 2
fi

open -a RobloxStudio --args -localPlaceFile "$PLACE"
for _ in $(seq 1 40); do
	pgrep -x RobloxStudio >/dev/null && break
	sleep 2
done
COUNT=$(pgrep -x RobloxStudio | wc -l | tr -d ' ')
echo "Studio PIDs=$COUNT place=$(basename "$PLACE")"
[[ "$COUNT" == "1" ]] || { echo "BLOCKER: expected 1 Studio"; exit 2; }
sleep 20