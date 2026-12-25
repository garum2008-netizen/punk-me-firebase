#!/usr/bin/env bash
# Local static checks for Ch1 House13 spawn / parenting / HUD (no Studio).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/src"
fail=0

check() {
  local desc="$1"
  local pattern="$2"
  local file="$3"
  if grep -q "$pattern" "$ROOT/$file"; then
    echo "[ok] $desc"
  else
    echo "[FAIL] $desc — missing in $file"
    fail=1
  fi
}

check "SpawnLocation at (-5, 3, -5)" 'spawn.Position = Vector3.new(-5, 3, -5)' \
  src/ServerScriptService/WorldBuilder.lua
check "House13 parented via build(parent)" 'house.Parent = parent' \
  src/ServerScriptService/WorldBuilder.lua
check "World folder under workspace" 'worldFolder.Name = "World"' \
  src/ServerScriptService/GameServer.lua
check "WorldDiagnostics publish" 'WorldDiagnostics.publish' \
  src/ServerScriptService/WorldBuilder.lua
check "Studio profile reset attr" 'PunkMeResetStory' \
  src/ServerScriptService/ProfileService.lua
check "HUD seed function" 'seedHudFromQuestDefaults' \
  src/StarterPlayer/StarterPlayerScripts/ClientBootstrap.client.lua
check "prebuilt world skip" 'WorldBuilder.isPrebuilt' \
  src/ServerScriptService/WorldBuilder.lua
check "bootstrap log" 'Bootstrap.server.lua running' \
  src/ServerScriptService/Bootstrap.server.lua

if ! python3 scripts/verify_port_rbxlx.py release/PunkMeAngel_Ep1_port.rbxlx 2>/dev/null; then
  if [ -f release/PunkMeAngel_Ep1_port.rbxlx ]; then
    echo "[FAIL] verify_port_rbxlx (rebuild with scripts/build_port.sh)"
    fail=1
  else
    echo "[skip] verify_port_rbxlx (no port yet)"
  fi
fi
check "ms_cold_open objective in config" 'ms_cold_open' \
  src/ReplicatedStorage/Config/MissingSignalQuest.lua
check "default story ms_cold_open" 'activeStepId = "ms_cold_open"' \
  src/ReplicatedStorage/Shared/QuestEngine.lua
check "Angelina C-v2 guide catalog" 'ch1_play_welcome' \
  src/ReplicatedStorage/Config/AngelinaC2GuideCatalog.lua
check "Angelina C-v2 voice manifest" 'AngelinaC2VoiceManifest' \
  src/ReplicatedStorage/Config/AngelinaC2VoiceManifest.lua
check "Angelina guide client HUD" 'AngelinaC2Guide' \
  src/StarterPlayer/StarterPlayerScripts/AngelinaC2Guide.client.lua
check "cemetery guide zone" 'zone_cemetery' \
  src/Workspace/Cemetery/zone_cemetery.model.json
check "Ch1 house spawn policy" 'ms_cold_open = true' \
  src/ReplicatedStorage/Config/Ch1PlaySpawn.lua
check "release player camera client" 'CameraType.Custom' \
  src/StarterPlayer/StarterPlayerScripts/Ch1PlayerCamera.client.lua
check "no studio street cam lock in play" 'PunkMeAcceptanceRun' \
  src/StarterPlayer/StarterPlayerScripts/Ch1ClientWorldGate.client.lua
check "Ch1 E2E lune simulator" 'ms_ch1_complete' \
  tests/lune/Ch1E2ESimulator.luau
check "ms ch1 replay action" 'ms_ch1_replay' \
  src/ServerScriptService/GameServer.lua
check "studio memory profile fallback" 'memoryOnlyStudio' \
  src/ServerScriptService/ProfileService.lua
check "Ch1 location registry" 'gang_street' \
  src/ReplicatedStorage/Config/Ch1LocationRegistry.lua
check "cemetery fork paths" 'ms_fork_left' \
  src/ServerScriptService/Ch1SceneEnvironments.lua
check "razor scene transition hook" 'ms_razor_path_picked' \
  src/ServerScriptService/GameServer.lua

echo "---"
if [[ "$fail" -eq 0 ]]; then
  echo "static_verify_ch1: PASS"
  exit 0
fi
echo "static_verify_ch1: FAIL"
exit 1