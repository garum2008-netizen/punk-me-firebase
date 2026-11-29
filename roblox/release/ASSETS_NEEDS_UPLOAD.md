# ASSETS_NEEDS_UPLOAD — Punk Me Angel Roblox

**Status:** inventory only. **No upload / publish** until owner GO. Roblox port currently uses **adapted visual** (Parts, SurfaceGui, BodyColors) — see `WorldTheme.lua`, `CharacterDresser.lua`, `WorldBuilder.lua`.

## 3D character meshes (GLB)

| Path (punk-me-firebase) | Character | Licence | Roblox action when GO |
|-------------------------|-----------|---------|------------------------|
| `assets/models/meshy/punk_pink.glb` | Angelina (punk pink) | Meshy **CC BY 4.0** — see `assets/models/meshy/LICENSE.txt` | Import as MeshPart / acc, attrib Meshy |
| `assets/models/meshy/cobalt.glb` | Player / cobalt preset | CC BY 4.0 | same |
| `assets/models/meshy/mohawk.glb` | Alternate hero | CC BY 4.0 | same |
| `assets/models/meshy/razor.glb` | Razor | CC BY 4.0 (shipped in web) | same |

## Story art plates (reference only — not uploaded)

| Path | Scene |
|------|--------|
| `docs/chapter1-story/art/01-title.png` | Title / band |
| `docs/chapter1-story/art/02-pumpkingrad-skyline.png` | Pumpkingrad |
| `docs/chapter1-story/art/03-house13.png` | House 13 interior |
| `docs/chapter1-story/art/04-street-razor.png` | Razor street |
| `docs/chapter1-story/art/05-cemetery.png` | Cemetery yard |
| `docs/chapter1-story/art/06-climax.png` | Tower / stall finale |

## Voice (MP3 / OGG) — needs rbxassetid upload

| Path | Use |
|------|-----|
| `docs/chapter1-story/voice-samples/ru_room.mp3` | House cold open |
| `docs/chapter1-story/voice-samples/ru_razor.mp3` | Razor lines |
| `docs/chapter1-story/voice-samples/ru_duel.mp3` | Duel |
| `docs/chapter1-story/voice-samples/ru_stall_ok.mp3` | Stall / Angelina |
| `docs/chapter1-story/voice-samples/ru_stall_miss.mp3` | Twist / fake Angelina |
| `assets/audio/voice/ru/*.ogg` | Full onboarding + intro slides |
| `assets/audio/voice/en/*.ogg` | EN |
| `assets/audio/voice/da/*.ogg` | DA |

Populate `roblox/src/ReplicatedStorage/Config/VoiceManifest.lua` after upload.

## Web world / textures (qa + world3d)

Representative paths under `punk-me-firebase` (not exhaustive):

- `qa/v21/*.png` — room, street, cemetery, city screenshots from web build
- World3D runtime bundles under `assets/` and build output (not copied to Roblox)

These require owner decision on which meshes/textures map to Roblox instances.

## Roblox defaults in use (no upload)

| Asset type | Id | Note |
|------------|-----|------|
| R15 animations | 507766666, 507777826, … | Listed in `ASSETS.md` |