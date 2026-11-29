# M1 (Roblox Ch1) — status

**Decision:** Roblox-first, owner GO private upload (2026-11-29 22:21 CET).  
**Acceptance:** UNCUT playthrough video + uploaded asset IDs + no void/Label/noise.

## Verdict: **BLOCKED** (not done)

Cannot claim M1 pass without upload IDs and owner-grade UNCUT capture.

### Blocker A — Open Cloud / upload credentials

On this agent machine **none** of these are set:

- `ROBLOX_OPEN_CLOUD_KEY`
- `ROBLOX_UNIVERSE_ID`
- `ROBLOX_PLACE_ID`
- `ROBLOX_GROUP_ID` / `ROBLOX_CREATOR_USER_ID` (for asset creator)

`roblox/scripts/upload_private_assets.sh` exits **2** until the key exists.  
**Owner action (no agent browser/login):** add API key to env/secret store with **Create Asset** scope; optional universe/place for smoke. Re-run upload script or Studio import in Inna's session, then fill `RobloxAssetIds.lua` / `VoiceManifest.lua` from `release/UPLOADED_ASSET_IDS.json`.

### Blocker B — UNCUT screen recording

Acceptance requires human-viewable **UNCUT** Ch1 playthrough (world frame 1, no Label, clean audio, full quest through `ms_ch1_complete`).  
Agent has **no** Roblox Open Cloud key and must **not** automate browser login. Studio may be used for Punk Me only, but **recording is not complete** on this run.

### Code delivered this milestone (partial)

- `WorldBuilder.isPrebuilt`: partial bake (~15 parts) no longer skips full runtime build in Play.
- `scripts/upload_private_assets.sh` + this status doc.
- Prior: fixed `Bootstrap` under `ServerScriptService`, `build_port.sh`, `verify_port_rbxlx.py`.

### Residuals (honest)

- Meshes still **Part/humanoid** unless GLB asset ids uploaded and wired.
- `VoiceManifest` `robloxAudioId` fields **empty** until upload.
- Edit mode shows **partial** House13; Play should build **full** Angel City (check Output for `WorldBuilder.build`).
- Ch2–5 logic exists; **not** in M1 scope.

### PR #83 large diff note

PR **#83** is **+2 files / +146 lines** vs parent branch `cursor/roblox-missing-signal-ch1-4a5c` (PR #82).  
GitHub may show **+72k lines** if the **PR base is `main`**: PR #82 already carries large binary `.rbxlx` history; not caused by the docs commit.