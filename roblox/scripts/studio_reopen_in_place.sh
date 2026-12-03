#!/usr/bin/env bash
# Owner policy: never quit/relaunch Studio. Reload the place manually in the open window.
# This script only checks state and prints the path to open via File > Open… (same window).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PLACE="$ROOT/release/PunkMeAngel_Ep1_acceptance.rbxlx"
COUNT=$(pgrep -x RobloxStudio | wc -l | tr -d ' ')
echo "Studio PIDs=$COUNT"
echo "Acceptance place (File > Open… in existing window): $PLACE"
if [[ "$COUNT" -gt 1 ]]; then
	echo "WARN: multiple Studio PIDs — close extra windows via Studio UI (do not kill parent)."
fi
if [[ "$COUNT" -eq 0 ]]; then
	echo "BLOCKER: no Studio window — owner must open Studio once; agent must not launch it."
	exit 2
fi
exit 0