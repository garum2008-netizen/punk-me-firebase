# Manual Studio checklist — Punk Me Angel Ch1 (Missing Signal)

**Owner only.** No upload / publish. Rebuild port: `roblox/scripts/build_port.sh` (must pass `verify_port_rbxlx.py`).

## File to open

| Item | Path |
|------|------|
| **Place file** | `/Users/innakragh/Developer/worktrees/punk-me-roblox/roblox/release/PunkMeAngel_Ep1_port.rbxlx` |
| **SHA-256** | `roblox/release/LATEST_PORT_SHA256.txt` |

---

## Step 1 — Open (Edit mode, **no Play yet**)

1. Open `PunkMeAngel_Ep1_port.rbxlx`.
2. **Explorer → Workspace → World → House13** — you must see **Floor**, **rug**, walls, **SpawnLocation** (pink), etc. **Not** empty sky only.
3. **Workspace** attributes: `PunkMeResetStory` = true, `PunkMeAutoPlaytest` = false.
4. **ServerScriptService** must contain **Script `Bootstrap`** (not a root-level Script named `ServerScriptService`).

**FAIL (do not Play):** only starfield in viewport, or `World` empty, or no `Bootstrap` under `ServerScriptService`.

---

## Step 2 — Play (F5)

1. **View → Output**.
2. Press **F5**. Wait for spawn (should be seconds, not minutes).

### Expected Output

```
[PunkMeServer] Bootstrap.server.lua running
[PunkMeServer] GameServer.start
[PunkMeServer] WorldBuilder: pre-baked world present, skip rebuild
[PunkMeServer] World ready; prebuilt= true
[PunkMeDiag] SpawnLocation=(-5.0, 3.0, -5.0)
[PunkMeServer] Spawned … at (-5.x, …)
```

### Screen (cold open `ms_cold_open`, quest `q_ms_missing_signal`)

- House 13 room visible (violet floor, magenta rug, walls).
- Top-left objective: **«АНГЕЛИНА ПРОПАЛА. Последний сигнал — Дом 13…»** — not `Label`, not «Башня» as first objective.
- Center cold-open card; Angelina panel text; RU/UK/EN/DA row.

**Controls:** W A S D, Space, E (or touch E button).

### FAIL

- Starfield only after Play (server never booted — wrong port file or missing Bootstrap).
- Void + single orange block + «Башня» prompt (old save/wrong spawn) — stop, note Output.
- HUD stuck on Roblox default **`Label`**.

---

## Step 3 — Stop

Stop Play (Shift+F5). Keep one Studio window open to save memory.