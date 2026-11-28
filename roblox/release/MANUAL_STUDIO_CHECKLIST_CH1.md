# Manual Studio checklist — Punk Me Angel Ch1 (Missing Signal)

**Owner only.** No upload, publish, or asset pipeline. Prefer **one** Studio window to avoid “Low System Resources.”

## File to open

Use the latest stamped port (or rebuild with Rojo first):

| Item | Path |
|------|------|
| **Place file** | `/Users/innakragh/Developer/worktrees/punk-me-roblox/roblox/release/PunkMeAngel_Ep1_port.rbxlx` |
| **SHA-256** | See `roblox/release/LATEST_PORT_SHA256.txt` |
| **Optional live sync** | From `roblox/`: `rojo serve default.project.json` → Studio **Rojo plugin** → Connect (do not run both stale `.rbxlx` and unsynced edits unless intentional) |

**Close other Studio places first** if the machine showed low resources (Kids/Talk&Grow can stay open only if you accept the memory cost).

---

## Pre-Play (Edit mode) — quick structure

1. Open the place file above (double-click or Studio → **File → Open**).
2. **View → Explorer**:
   - `Workspace.StreamingEnabled` = **false** (set in Rojo project).
   - `Workspace` attributes: `PunkMeResetStory` = **true**, `PunkMeAutoPlaytest` = **false**.
3. Before Play you may see `Workspace.EditPreview` (editor-only floor). That is **not** the runtime world.

---

## Play (F5) — server must build world

1. **View → Output** (filter: leave default).
2. Press **F5** (Play). Use **Stop** (not closing Studio) when done.
3. **Do not** enable auto-upload / publish / “Save to Roblox.”

### Expected server Output (order may vary slightly)

Look for these **substrings** (copy/paste into Output search):

```
[PunkMeServer] Bootstrap.server.lua running
[PunkMeServer] GameServer.start
[PunkMeServer] WorldBuilder.build
[PunkMeServer] World built
[PunkMeDiag] World parent=Workspace.World
[PunkMeDiag] House13 children=
[PunkMeDiag] World BasePart count=
[PunkMeDiag] World AABB min=
[PunkMeDiag] World AABB max=
[PunkMeDiag] SpawnLocation=(-5.0, 3.0, -5.0)
[PunkMeServer] Spawned
```

**Static expectation (from source):**

- `SpawnLocation` position **`(-5, 3, -5)`** under `Workspace.World.House13`.
- House floor part `Floor` at **`(0, 0, 0)`**, size **40×1×40** (violet).
- `House13` is parented to **`Workspace.World`** (not `ServerStorage`).

**FAIL if:** only starfield + a single orange block, no violet floor/walls, or `SpawnLocation` missing under `House13`.

### Expected client Output

After world build replicates:

```
[PunkMeClient]
[PunkMeDiag] ...
```

(same `PunkMeDiag` block as server, via `workspace.PunkMeDiagReport` attribute)

---

## Explorer during Play (server view)

1. Expand **`Workspace` → `World` → `House13`**.
2. Confirm children include at minimum: `Floor`, `rug`, `wall_back`, `wall_left`, `wall_right`, neon windows, `ms_phone`, `ms_lamp`, **`SpawnLocation`** (hot pink), `zone_room`, etc.
3. Select **`SpawnLocation`** — Properties → Position **(-5, 3, -5)**.
4. Avatar should stand **inside** the room (violet floor/magenta rug), **not** at city coords (~88, 6, -65) near `ms_tower_screen`.

---

## What the screen should show (cold open `ms_cold_open`)

**Quest / HUD (top-left `QuestObjective`):**

- Russian (default): starts with **«АНГЕЛИНА ПРОПАЛА. Последний сигнал — Дом 13…»**
- **Not** «Башня» as the **objective** line on first load.
- **No** default Roblox placeholder **`Label`** on quest or Angelina panels.

**Angelina panel (bottom-right):**

- Text from **`ms_cold`** Angelina line (not empty, not `Label`).

**Center cold-open card:**

- Title: **«АНГЕЛИНА ПРОПАЛА. ПОСЛЕДНИЙ СИГНАЛ — ДОМ 13»**
- Button **«Дальше»** (enabled after ~7s).

**Language row:** RU / UK / EN / DA buttons visible.

**World visuals (approximate, not art-final):**

- Enclosed room: **dark violet floor**, **magenta rug**, **purple walls**, **cyan/pink neon window strips**, lamp/phone props — **not** empty starfield void.

**Proximity prompt at spawn:**

- Should **not** be **Missing Signal · Башня** on first frame (that prop is far away in `City`).

---

## Optional: verify quest state in Output

With `PunkMeResetStory = true`, new Play session should start **`q_ms_missing_signal` / `ms_cold_open`** (check `ProfileUpdated` / quest HUD after cold card).

---

## Stop

1. **Stop** Play (Shift+F5 or Stop button).
2. Do **not** close other owners’ Studio sessions unless you intend to.

---

## If something fails

| Symptom | Likely cause | Check |
|--------|----------------|-------|
| Void + starfield | Server scripts not running | `ServerScriptService.Bootstrap` exists; Output has `Bootstrap.server.lua running` |
| Orange block only, «Башня» prompt | Old save / wrong position | `PunkMeResetStory=true`; look for `[PunkMeServer] Spawned at (-5.x, …)` |
| HUD still `Label` | Client bootstrap not running | `StarterPlayerScripts.ClientBootstrap`; quest text seeded before profile |
| No `World` folder | `GameServer.start` failed | Errors above `WorldBuilder.build` in Output |

No automated Play from agents until owner explicitly re-authorizes Studio.