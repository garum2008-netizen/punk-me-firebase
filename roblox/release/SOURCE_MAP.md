# SOURCE_MAP — Punk Me Angel Roblox port (t1780u)

## Canonical story source (web)

| Item | Location | Commit / PR |
|------|----------|-------------|
| Missing Signal screenplay JSON | `garum2008-netizen/punk-me-firebase` → `data/story/missing-signal/screenplay.json` | PR **#79** @ `eb99c18` |
| Quest registry (web + Roblox ids) | `docs/release/QUEST_TABLE.md` | PR **#44** lineage |
| Chapter 1 art / story bible | `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/` | `STORY_BIBLE.md`, `STORYBOARD.md`, `art/*.png`, `RU_VOICE_LINES.md` |
| Location design TZ | `docs/PUNK_ME_TZ_locations.md` (repo + worktree copy) | reference only |

## Roblox port (this worktree)

| Item | Path |
|------|------|
| Branch | `cursor/roblox-missing-signal-ch1-4a5c` (draft PR **#82**) |
| Rojo project | `roblox/default.project.json` |
| Quest data | `roblox/src/ReplicatedStorage/Config/MissingSignalQuest.lua`, `QuestTable.lua` |
| World layout (procedural) | `roblox/src/ServerScriptService/WorldBuilder.lua` |
| Scene ↔ step map | `roblox/release/MISSING_SIGNAL_SCENE_MAP.md` |
| Built place | `roblox/release/PunkMeAngel_Ep1_port.rbxlx` |

## Materials used vs not available locally

**Used in port (logic/text):**

- Screenplay steps, objectives, and cold-open card text from PR #79 JSON (mirrored in `MissingSignalQuest.lua` + `AngelinaLines.lua`).
- Character ids: Angelina (guide voice/UI), Razor, Spark, mom Lida, Shnurok — names and quest beats from screenplay.
- `docs/chapter1-story/art/*.png` — reference for layout tone only; **not** imported as Roblox meshes (no upload per owner rules).

**Not ported (would need owner assets / publish):**

- Original 3D GLB/world3d geometry from web game (`world3d-v2`, Halloween build).
- `voice-samples/*.mp3` and `VoiceManifest.lua` studio audio ids (empty placeholders).
- Custom character meshes / Marketplace catalog items — NPCs are R15 `CreateHumanoidModelFromDescription` stubs in `RigFactory.lua`.
- Firebase-hosted textures, UI skins, and live save data.

## Edit vs Play (empty Studio viewport)

`World` under Workspace is **empty in Edit mode** by design: `GameServer.start()` calls `WorldBuilder.build()` on the **server when Play starts**. A small `EditPreview` floor in the place file is visible before Play; full House 13 / Pumpkingrad geometry appears after Play (F5).