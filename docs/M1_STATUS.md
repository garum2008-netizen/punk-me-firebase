# M1 (Roblox Ch1) — status

**Decision:** Roblox-first, full Ch1 in code (2026-11-29).  
**Acceptance:** UNCUT playthrough video + asset manifest (upload ids optional for code pass).

## Verdict: **CODE READY** · **UPLOAD IDS PENDING** · **VIDEO: waiting (single Studio window)**

### Owner steer 22:29 CET — single window

Agent **must not** open new Studio/Player/browser windows (`open -n` banned).  
UNCUT recording: reuse **one** existing Studio → **File → Open** `release/PunkMeAngel_Ep1_acceptance.rbxlx` → Play solo.  
Script: `./scripts/studio_acceptance_record.sh` (builds place only unless `PUNKME_ALLOW_RECORD=1` and exactly **one** `RobloxStudio` PID).

**Agent note:** earlier runs accidentally spawned extra Studio instances; do not add more. Close extras only if Inna chooses — agent will not open/close windows.

## Verdict detail

### Delivered this pass

- Full runtime `WorldBuilder` in Play (pre-bake is edit-only; `isPrebuilt` threshold avoids skipping full city).
- Chapter 1 ending UI (`ch1EndFrame`) on `ms_ch1_complete` / `chapterComplete[1]`.
- Narrator subtitle bar + Angelina host lines (text until `VoiceManifest` / `AssetSwapManifest` ids filled).
- `AssetSwapManifest.lua` for mesh/audio rbxassetid swap after upload.
- Atmosphere lighting pass; orange MS props → neon theme.
- `default.acceptance.project.json` + `PunkMeAcceptanceRun` / `PunkMeFastAcceptance` for deterministic `DevPlaytest` capture.
- `scripts/studio_acceptance_record.sh` (agent-owned UNCUT capture).
- `build_port.sh` + `verify_port_rbxlx.py` PASS; **lune 17/17** PASS.

### Open Cloud (not blocking code)

On this worker: `ROBLOX_OPEN_CLOUD_KEY` / universe / place still unset.  
Owner handles upload; wire ids into `AssetSwapManifest` + `VoiceManifest` only.

### Residuals (honest)

- Avatars/NPCs remain styled Parts until GLB asset ids are wired.
- Acceptance video may use server-driven `DevPlaytest` (not hand-played prompts); same quest events as manual Ch1.
- Edit mode: partial `emit_ch1_workspace` preview (~15 parts); Play builds full world.
- Ch2+ quests exist in engine but are outside M1 acceptance.

### Latest port SHA

See `roblox/release/LATEST_PORT_SHA256.txt` after `./scripts/build_port.sh`.