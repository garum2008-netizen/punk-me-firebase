# Playtest status — Punk Me Angel port (t1782u)

**Verdict: PLAY FIXED — House 13 + HUD visible in Client Play after Rojo server fix (2026-11-28).**

## Root cause (void / starfield)

1. **Rojo:** `ServerScriptService` mapped with `init.server.lua` at folder root became a **root-level Script** named `ServerScriptService`, so **no server scripts ran** in Play.
2. **Fix:** `default.project.json` adds `$className: ServerScriptService`; `init.server.lua` → `Bootstrap.server.lua` with `require(script.Parent.GameServer)`.
3. **Stale Studio tab:** Saving `PunkMeAngel_Ep1_port.rbxlx` on disk does not reload an already-open place — open the **timestamped** `PunkMeAngel_Ep1_port.YYYYMMDD-HHMMSS.rbxlx` or a new `open -n` instance.

`StreamingEnabled` is **false** in project. World is under `workspace.World` (replicated). `LightingSetup` no longer clears skybox strings (void starfield).

## Confirmed session

| Field | Value |
|-------|--------|
| Place SHA-256 | `59aa0633c4196c82356f5575255f1c2a7a5935c22c7f8cc41e84213a5d4a1741` |
| Studio PID | `87367` (fresh `open -n` on stamped port file) |
| Client view | House 13 floor/rug/windows, Missing Signal HUD, zones — see `play-captures/03-house13-fixed.png` |
| Play stopped | **Yes** — F5 stop on Punk Me PID only; Kids/other Studio windows **not** closed |

## Remaining

- Full timed capture reel through `DevPlaytest` finale (script + focus).
- Studio Output `[PunkMeServer]` lines not in file log grep (use Output panel / MCP when enabled).

No upload / publish.