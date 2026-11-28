# Playtest status — Punk Me Angel port (t1782u)

**Verdict: PARTIAL — Play starts on `PunkMeAngel_Ep1_port.rbxlx`; Ch1 walkthrough NOT CEO-accepted.**

## Session (2026-11-28)

| Field | Value |
|-------|--------|
| Studio PID (port file) | `73510` (`lsof` → `PunkMeAngel_Ep1_port.rbxlx`) |
| Place SHA-256 | `69951a0a19c1bb8d1522f5d3ee7feb203e83ea5da3e0d28057b7de2797450f96` |
| Play mode | **Confirmed** — `StudioGameStateType_PlayClient` + `PlayServer` in log for port path (`playtest_log_tail.txt` in evidence store) |
| KidsAndGrow | Not closed |
| Upload / publish | None |

## What ran

- `studio_playtest_punk.sh` with `PUNKME_STUDIO_PID=73510` (reuse existing port window).
- `DevPlaytest` auto quest (`workspace.PunkMeAutoPlaytest=true`) — **no `[PunkMePlaytest]` lines in Studio file log grep** (Output panel text not in `FLog`).

## Visual result

- Client viewport during Play: **dark void / starfield**, default R15 avatar — **not** procedural House 13 from `WorldBuilder.lua` (world build or client replication failure under investigation).
- Prior capture `03-house13.png` shows Studio in Play on port file but same void (not Cursor IDE).
- Timed capture loop often **falls back to full-screen** when Accessibility window bounds are empty; use fixed region `182,64,1280,884` when Studio frontmost (`02-cold-open-windowed.png`).

## Blockers for full PASS

1. Focus / capture: bring **Roblox Studio** (port window) frontmost before F5 and each shot.
2. World not visible in client Play — verify `GameServer.start()` → `WorldBuilder.build()` on server and replication.
3. Studio MCP still **off** in UI; not wired to this agent session.
4. Muted audio via `osascript` system volume; no publish.

## Evidence

`…/artifacts/roblox-port-t1780u/play-captures/`, `playtest_log_tail.txt`, `studio_output_last.log`.