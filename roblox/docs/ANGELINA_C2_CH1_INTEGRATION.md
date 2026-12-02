# Angelina C-v2 — Roblox Chapter 1 integration

## Built in this branch

| Area | Path |
|------|------|
| Dialogue catalog (RU/EN, emotions, triggers) | `roblox/src/ReplicatedStorage/Config/AngelinaC2GuideCatalog.lua` |
| Source JSON (TTS input) | `roblox/content/angelina_c2_guide.json` |
| Voice manifest (`lineId` + `lang` → file + `robloxAudioId`) | `roblox/src/ReplicatedStorage/Config/AngelinaC2VoiceManifest.lua` (generated) |
| Emotion portrait manifest (6 PNGs) | `roblox/src/ReplicatedStorage/Config/AngelinaC2EmotionManifest.lua` (generated) |
| C-v2 emotion PNGs | `roblox/assets/angelina_c2/emotions/*.png` |
| Local MP3 VO (edge-tts) | `roblox/assets/audio/angelina_c2/{ru,en}/*.mp3` |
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

Regenerate VO:

```bash
cd roblox && pip install edge-tts && python3 scripts/build_angelina_c2_vo.py
```

## Validation run on this VM

```bash
cd roblox && bash scripts/check.sh
cd roblox && bash scripts/static_verify_ch1.sh
```

`scripts/build_port.sh` was **not** run here unless noted in the agent summary (full bake needs lune + large workspace).

## Blockers for Roblox Player test (honest)

| Resource | Status on agent VM |
|----------|---------------------|
| Roblox Open Cloud API key | **Not available** — no upload script execution |
| `robloxAudioId` on voice manifest | **Empty** — audio plays only after private upload + ID fill |
| `robloxImageId` on emotion manifest | **Empty** — HUD shows emotion badge + subtitle until Decal/Image upload |
| Desktop Roblox Player + logged-in test account | **Not available** — no Studio/Player capture claimed |
| Paid TTS / APIs | **Not used** (edge-tts only) |

### Owner upload checklist

1. Upload each `roblox/assets/audio/angelina_c2/{ru,en}/{lineId}.mp3` as Audio (private).
2. Copy asset IDs into `AngelinaC2VoiceManifest.lua` `robloxAudioId` fields (or re-run generator with a post-upload step).
3. Upload six `roblox/assets/angelina_c2/emotions/{emotion}.png` as Image/Decal; fill `AngelinaC2EmotionManifest.lua`.
4. Optional: upload reference `roblox/assets/angelina_c2/angelina-teen-C-v2-ref.png` for marketing only.

After IDs are set, play Missing Signal from House 13 spawn: welcome lines → hall → punk room → street (Razor) → cemetery zone.