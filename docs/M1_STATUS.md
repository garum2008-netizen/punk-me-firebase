# M1 Ch1 — status (CEO review response)

**Last update:** 2026-11-29 23:05 CET

## Verdict: **NOT COMPLETE — CLIENT STREET NOT VERIFIED**

CEO rejection is **correct**. Automated Client-tab captures still show void/gradient/black, not the reference street.

### Root causes found (this pass)

| Issue | Fix (in branch) | Verified on Client tab? |
|-------|-----------------|-------------------------|
| `WorldBuilder.isPrebuilt` returned false when `PunkMePrebaked` missing → **Play wiped 1377-part bake** | Count parts (≥800) + House13 + Ch1SpawnVista | **No** (still black/void captures) |
| Client `coldOpenDone` never synced from server → cold-open UI frozen 3+ min | Dismiss overlay when step ≠ `ms_cold_open`; acceptance auto-dismiss 2.5s | Partial |
| Spawn/camera started in house interior, not street vista | `Ch1SceneAnchors`, vista spawn default, shared anchors | **No** |
| `LightingSetup` forced `StarCount = 0` | Restored moon/stars | Unknown |
| Sparse bake (~233) | **1377 parts** dense vista row | In rbxlx yes, Client view no |
| «Помоги» visible immediately | Hidden until **60s** on same step (whole Angelina panel) | Needs re-check |

### Bake / code

- **Parts in acceptance file:** **1377** (`verify_port_rbxlx.py` PASS ≥800)
- **Branch:** `cursor/roblox-m1-ch1-8af2` (latest push)
- **Hoist experiment:** `GameServer.start` moves `Ch1SpawnVista`, `House13`, `Street`, `City`, `Cemetery` to `Workspace` root after load

### Artifacts (latest attempts — **do not treat as PASS**)

| Timestamp | Frame / mp4 | Visual (honest) |
|-----------|-------------|-----------------|
| 225501 | frame + 15 stills | Still void / cold-open gradient; scene 10 black |
| 225912 | stills + mp4 | Client tab nearly black; no street/buildings |

Paths: agent store `…/artifacts/punk-me-ch1-*-20261129-225*.png/mp4`

### EXACT BLOCKER for autonomous verify

1. **Client viewport** does not show baked geometry despite **1379 parts under `World` in rbxlx** (XML verified). Automated `studio_verify_one_window.sh` captures remain void/black.
2. Need one manual Play (Client tab) with **Output** lines:
   - `[PunkMeServer] World ready; prebuilt= true`
   - `[PunkMeClient] World parts visible: <N>` (`PunkMeClientPartCount` attribute)
3. If `N >= 400` but viewport still empty → camera/render issue; if `N ~ 0` → replication/load issue (check Rojo live sync, Studio session).
4. **Studio process count:** verify script requires **exactly 1** `RobloxStudio` PID (had 2 during last run).

### Not claiming

- Ch1 complete
- Reference-matched first frame
- Scene-to-scene visual progression

### Next engineering steps (autonomous)

1. Confirm client part count via Output / `PunkMeClientPartCount`
2. If replication OK: lock street `Custom` camera to `Ch1SceneAnchors.STREET_LOOK`; remove competing camera code
3. Re-run verify only after first frame visually matches reference (side-by-side with `ch1_street_reference_owner.jpg`)