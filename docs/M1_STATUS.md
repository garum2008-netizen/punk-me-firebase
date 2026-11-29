# M1 Ch1 — status (honest)

**Last update:** 2026-11-29 22:46 CET

## Verdict: **CH1 AUTO PASS RECORDED · CH2 HANGOUT DRESSING BAKED**

### This turn (22:41 owner: full Ch1 automatic)

| Deliverable | Result |
|-------------|--------|
| Static bake | **233 Parts**, 9 Models — `verify_port_rbxlx.py` **PASS** |
| Ch1 scenes (baked) | `Ch1SpawnVista` + `Ch1SceneEnvironments` (house interior, street, city tower/square, cemetery crypt, Ch2 hangout trusses) |
| Transitions | `Ch1SceneTransitions` + `DevPlaytest` teleports per Missing Signal step |
| Studio (1 window) | `studio_verify_one_window.sh` **OK** |

### Artifacts (agent store)

| Artifact | Path |
|----------|------|
| Reference (owner) | `…/artifacts/ch1_street_reference_owner.jpg` |
| First Play frame | `…/artifacts/punk-me-ch1-frame-20261129-224402.png` |
| Scene stills (timed, 16) | `…/artifacts/ch1-scenes-20261129-224402/01-play.png` … `16-play.png` |
| Uncut Ch1 mp4 | `…/artifacts/punk-me-ch1-acceptance-20261129-224402.mp4` (also `punk-me-ch1-acceptance-latest.mp4`) |

### Honest visual notes

- Acceptance run drives **full** `DevPlaytest` (`PunkMeAcceptanceRun` + `PunkMeFastAcceptance`).
- First frames are **ms_cold_open** (House 13 interior camera); full **reference street vista** appears from **ms_street** onward in the playthrough stills/mp4.
- Help **«Помоги»** hidden during cold open (angelina panel off until after cold open).
- `FULL_SEASON_PLAN.md` not present in repo; Ch1 steps = `MissingSignalQuest.lua` + `DevPlaytest` sequence.

### Ch2 (started)

- `Ch1SceneEnvironments.buildHangoutCh2` baked under `Construction/` (neon trusses, stage).
- Quest `q_ch2_hangout` logic unchanged; next: dedicated Ch2 plaza bake + transition wiring after Ch1 owner sign-off.

### Residuals

- NPCs still placeholder rigs (`AssetSwapManifest`).
- Some PointLights applied at Play via `WorldBuilder.afterStaticLoad`.
- Open Cloud / publish owner-side.