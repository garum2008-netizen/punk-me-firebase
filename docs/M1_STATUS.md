# M1 Ch1 — status

**Last update:** 2026-11-30 13:31 CET (Run 22, owner t1846)

## Verdict: **NOT COMPLETE — reference still not matched**

Owner Studio session **PID 97728**, place `PunkMeAngel_Ep1_acceptance.rbxlx` (903→**922** parts after code polish).

### One capture pass (owner screen, no relaunch)

| Artifact | Path |
|----------|------|
| Still | `…/artifacts/punk-me-ch1-frame-20261130-091435.png` |
| MP4 ~130s | `…/artifacts/punk-me-ch1-acceptance-20261130-091435.mp4` |

**Honest visual:** Street axis + lamps + neon graffiti visible; camera still **too high** (much sky); window grids read **flat/banded** vs reference; **House 13 neon 13 + violet beacon** not clearly at vanishing point. **No PASS.**

Log (earlier Play on same session): `WorldBuilder.build` + **4974 instances** / **2105 client parts** → bake was **rebuilt in Play** (fixed in code: skip hoist when prebuilt).

### Code checkpoints (this run)

| Change | Purpose |
|--------|---------|
| `GameServer` — hoist only when **not** prebuilt | Keep 903/922-part file bake in `World` |
| `WorldBuilder.isPrebuilt` — `FindFirstChild(..., true)` | Detect baked `House13` / `Ch1SpawnVista` |
| `Ch1SpawnVista` — wet glass overlay, dimmer windows | Wet asphalt + facade lights |
| `Ch1ClientWorldGate` — FOV 62 | Eye-level street framing |
| `Ch1SceneEnvironments.buildHangoutCh2` | Ch2 hangout backdrop, mural, crowd silhouettes |
| `docs/OWNER_STUDIO_CHECK_CH1.md` | Owner manual Play checklist |

### Bake / checks (one pass)

- **Parts:** **922** (`build_port`, `verify_port_rbxlx.py` PASS ≥800)
- **Lune:** 17/17
- **Rojo:** `default.acceptance.project.json` builds
- **StyLua/Selene:** not run (`stylua` absent on PATH)

### Owner policy (t1845)

- Save place **File → Save to File** after in-session edits (same path).
- Agent: **commit+push** after each meaningful step; **no** repeat captures.

### Unverified until owner reopens refreshed acceptance

- Client still vs `ch1_street_reference_owner.jpg`
- `pre-baked world present, skip rebuild` on Play
- Ch1 uncut MP4 after **matched** still
- Ch2 hangout visuals in Play

### Run 22 (human pace, PID 97728)

- **Reload `efeb17d`:** slow **File → Open from File** — macOS open sheet stayed on screen; could not confirm disk reload (no new log `open place`).
- **File → Save to File** once (slow menu).
- **Play capture:** `punk-me-ch1-frame-20261130-132806.png` is **black** (open dialog covered viewport); **MP4 invalid — not a deliverable**.
- **Dismissed** stuck dialog (Escape ×2, slow).
- **Disk after code:** **923 parts** (`efeb17d` + Run 22 → new commit on branch).

**Owner unblock (one action, human):** With dialog cleared, **File → Open from File** → `release/PunkMeAngel_Ep1_acceptance.rbxlx` (latest from git), then **Save to File**. Agent will not relaunch Studio.

### Branch

`cursor/roblox-m1-ch1-8af2` — latest Run 22 commit pushed.