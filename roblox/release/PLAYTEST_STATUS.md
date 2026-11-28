# Playtest status — Punk Me Angel port (t1782u)

**Verdict: prior capture `03-house13-fixed.png` was NOT a House 13 pass** — CEO review: starfield void, player on a single orange interact prop (likely `ms_tower_screen` at city coords), default Roblox `TextLabel` text **"Label"**, proximity prompt **Missing Signal · Башня** — not cold-open HUD.

## Likely causes (addressed in code this turn — not re-Play-tested yet)

| Issue | Fix |
|-------|-----|
| Saved profile / `DevPlaytest` advanced to late MS step | `PunkMeResetStory=true` in Studio → fresh `ms_cold_open`; `PunkMeAutoPlaytest=false` |
| Player far from House 13 | Server teleports to `House13` `SpawnLocation` after load |
| HUD `Label` defaults | Seed quest + `AngelinaLines` before `ProfileUpdated`; empty initial text |
| World audit | `WorldDiagnostics.publish` → Output + `workspace.PunkMeDiagReport` (client prints) |

## Studio scheduling (t1783u)

**Agents must not launch Studio/Player** until owner re-authorizes (low system resources). Owner manual steps: `MANUAL_STUDIO_CHECKLIST_CH1.md`. Local gate: `scripts/static_verify_ch1.sh`.

## Rojo server fix (retained)

`Bootstrap.server.lua` under real `ServerScriptService` service (`default.project.json` `$className`).

No upload / publish.