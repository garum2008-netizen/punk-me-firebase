# Angelina C-v2 — Roblox Chapter 1 integration

## Roblox assets (InnaKragh, private upload)

All **24** C-v2 assets are uploaded privately to **InnaKragh** via Creator Hub and wired in-repo:

| Kind | Count | Manifest |
|------|-------|----------|
| Emotion **Image** portraits (Decals also on account) | 6 | `AngelinaC2EmotionManifest.lua` → `robloxImageId` |
| Chapter 1 guide **Audio** (RU + EN) | 18 | `AngelinaC2VoiceManifest.lua` → `robloxAudioId` |

HUD uses **Image** IDs on `ImageLabel.Image`; Decal IDs are noted as comments in the emotion manifest only.

## Built in this branch

| Area | Path |
|------|------|
| Dialogue catalog (RU/EN, emotions, triggers) | `roblox/src/ReplicatedStorage/Config/AngelinaC2GuideCatalog.lua` |
| Source JSON (TTS input) | `roblox/content/angelina_c2_guide.json` |
| Voice manifest | `roblox/src/ReplicatedStorage/Config/AngelinaC2VoiceManifest.lua` |
| Emotion portrait manifest | `roblox/src/ReplicatedStorage/Config/AngelinaC2EmotionManifest.lua` |
| C-v2 emotion PNGs (source) | `roblox/assets/angelina_c2/emotions/*.png` |
| Local MP3 VO (edge-tts source) | `roblox/assets/audio/angelina_c2/{ru,en}/*.mp3` |
| TTS build script | `roblox/scripts/build_angelina_c2_vo.py` |
| Server dedup + triggers | `roblox/src/ServerScriptService/AngelinaC2GuideService.lua` |
| Client HUD (portrait, blink, speak pulse, subtitles, RU/EN, Skip) | `roblox/src/StarterPlayer/StarterPlayerScripts/AngelinaC2Guide.client.lua` |
| Cemetery zone trigger | `roblox/src/Workspace/Cemetery/zone_cemetery.model.json` |
| GameServer hooks | `roblox/src/ServerScriptService/GameServer.lua` |

## Trigger map (once per lineId per run)

| Trigger | When |
|---------|------|
| `guide:play` | Player profile ready, Missing Signal quest (`MS_CH1`) |
| `zone:zone_hall` | `house_zone` while in House 13 hall |
| `zone:zone_room` | `house_zone` while in Punk Room |
| `event:ms_enter_street` | Quest event `ms_enter_street` |
| `zone:zone_cemetery` | Client enters `zone_cemetery` volume |

## Voice preset (owner sample1, free edge-tts)

- RU: `ru-RU-SvetlanaNeural`, `+8%`, `+12Hz`
- EN: `en-US-AvaNeural`, `+8%`, `+14Hz`

Regenerate local MP3s only (re-apply upload IDs after if slots are overwritten):

```bash
cd roblox && pip install edge-tts && python3 scripts/build_angelina_c2_vo.py
```

## Studio playtest (1 step)

**Full Chapter 1 build:** `/opt/cursor/artifacts/punk-me-roblox-ch1-full/punk-me-ch1-angelina-c2-full.rbxl`  
**Prior RC:** `/opt/cursor/artifacts/punk-me-roblox-rc/punk-me-ch1-angelina-c2-rc.rbxl`

In Roblox Studio, signed in as **InnaKragh**, open the RC place above, then **Play (F5)** — spawn inside lit House 13 (no street fly-in). Chapter 1 end screen includes **Начать заново / Play Again** (`ms_ch1_replay`). Workspace `PunkMeResetStory=true` in project JSON gives a fresh `ms_cold_open` each Studio session.

Chapter 1 polish (PR #84): C-v2 host stays pinned (neutral portrait after lines/skip), legacy bottom-right Angelina hint is hidden during `MS_CH1`, zone remotes are debounced once-per-run on the client, and the guide card reflows on mobile above touch controls.

## Validation

```bash
cd roblox && export PATH="$PWD/.tools/bin:$PATH"
lune run tests/lune/tests.luau
bash scripts/static_verify_ch1.sh
bash scripts/check.sh
rojo build default.project.json -o /opt/cursor/artifacts/punk-me-ch1-angelina-c2.rbxl
```

Tests assert all **6** emotion and **18** voice manifest entries have non-empty numeric Roblox asset IDs.