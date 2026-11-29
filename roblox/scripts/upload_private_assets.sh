#!/usr/bin/env bash
# Private upload of approved Punk Me assets (Meshy GLB, ogg VO) via Roblox Open Cloud.
# Requires owner-provided secrets on this machine — never commit keys or cookies.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API_KEY="${ROBLOX_OPEN_CLOUD_KEY:-}"
GROUP_ID="${ROBLOX_GROUP_ID:-}"
CREATOR_ID="${ROBLOX_CREATOR_USER_ID:-}"
OUT_JSON="${ROOT}/release/UPLOADED_ASSET_IDS.json"

if [[ -z "$API_KEY" ]]; then
  echo "BLOCKED: ROBLOX_OPEN_CLOUD_KEY is not set in the environment." >&2
  echo "Need: Open Cloud API key with asset:write (Create Asset) for Inna's account/group." >&2
  echo "Optional: ROBLOX_GROUP_ID or ROBLOX_CREATOR_USER_ID for creator targeting." >&2
  exit 2
fi

echo "Upload script ready but Roblox Create Asset API requires multipart + asset type per file."
echo "Implement in owner session or extend this script when key is present."
echo "Approved file list: release/ASSET_UPLOAD_SHORTLIST_PUNKME.md"
exit 3