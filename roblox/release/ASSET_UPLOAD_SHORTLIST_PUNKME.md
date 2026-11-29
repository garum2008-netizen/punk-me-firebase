# ASSET_UPLOAD_SHORTLIST_PUNKME

Owner **t1782u**: **NO upload GO**.
Regenerated 2026-11-28 after CEO shortlist review.

## Upload-ready (on disk)

- **Count:** 4
- **Total:** 14.00 MB (14,678,706 bytes)

| Path | SHA-256 | Bytes | Type | Role | License | Attribution | Ref |
|------|---------|------:|------|------|---------|-------------|-----|
| `/Users/innakragh/Developer/punk-me-firebase/assets/audio/voice/ru/intro_slide1.ogg` | `591e434f13e33f695b8f45cca4e6e4ddc42d25a24246ea8b833076eed60054ad` | 79,834 | Audio | Angelina welcome (RU) | Original PUNK ME (recorded VO) | — | VoiceManifest.lua angelina_welcome (ru) |
| `/Users/innakragh/Developer/punk-me-firebase/assets/models/meshy/cobalt.glb` | `58d5aa216b1e31efdbe4a94d8c007564b113b684b6a0405e02dea8e1e9e2a667` | 4,466,600 | Mesh | Player preset cobalt | CC BY 4.0 (Meshy) — named in LICENSE.txt | Cobalt (cobalt.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0. | AvatarPresets.lua (cobalt); ASSETS_NEEDS_UPLOAD.md |
| `/Users/innakragh/Developer/punk-me-firebase/assets/models/meshy/mohawk.glb` | `f66d5de96dac9c9f7226561e897517bcb2dea7fc85c117487b49cb073dc71e80` | 5,134,388 | Mesh | Player preset mohawk | CC BY 4.0 (Meshy) — named in LICENSE.txt | Mohawk (mohawk.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0. | AvatarPresets.lua (mohawk); ASSETS_NEEDS_UPLOAD.md |
| `/Users/innakragh/Developer/punk-me-firebase/assets/models/meshy/punk_pink.glb` | `6de041fea8d2a30b70f3a86f75f5806efe2edaa76c184cfb81bef88f5a1442d1` | 4,997,884 | Mesh | Angelina / Vienna hero mesh | CC BY 4.0 (Meshy) — named in LICENSE.txt | Neon Rebel (punk_pink.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0. | AvatarPresets.lua (vienna); ASSETS_NEEDS_UPLOAD.md |

## License unconfirmed

`assets/models/meshy/LICENSE.txt` quotes:

```
Neon Rebel (punk_pink.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0.
Mohawk (mohawk.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0.
Cobalt (cobalt.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0.

Attribution: 3D-модели созданы с помощью Meshy (meshy.ai), CC BY 4.0.
```

**`razor.glb` is not listed in LICENSE.txt** (only punk_pink, mohawk, cobalt). Listed here until owner confirms Meshy provenance.

- **Count:** 1
- **Total:** 4.62 MB

| Path | SHA-256 | Bytes | Role | Notes | Ref |
|------|---------|------:|------|-------|-----|
| `/Users/innakragh/Developer/punk-me-firebase/assets/models/meshy/razor.glb` | `6dcda4358f4100c3285b757c89760dc1dab306cae51813a80e8978031f825bf1` | 4,847,292 | Razor NPC mesh | Meshy CC BY 4.0 claimed in ASSETS_NEEDS_UPLOAD; **not named in LICENSE.txt** | AvatarPresets.lua (razor); ASSETS_NEEDS_UPLOAD.md |

## Reference only (not upload-ready)

None of these PNGs are loaded by rbx asset id or `ContentProvider` in the current Roblox src; `WorldBuilder.lua` builds procedural Parts only.

- **Count:** 6

| Path | SHA-256 | Bytes | Role | Why reference-only |
|------|---------|------:|------|-------------------|
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/art/01-title.png` | `801a606baf65fee6ed4da4b64fc32233227db3a9ae7eb08ccd89e9f81852d4fc` | 374,326 | Ch1 title plate | SOURCE_MAP.md only — no ContentProvider / ImageLabel in roblox src |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/art/02-pumpkingrad-skyline.png` | `f44821697a697b3f870cc1b56f68a50385b7c69fa5600e35552c137e7d78df48` | 314,679 | Pumpkingrad skyline | SOURCE_MAP.md only |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/art/03-house13.png` | `c04eccbe31658a09c264523fff91581a3124ca233c42bfafae0cfe113ecc1462` | 398,967 | House 13 interior art plate | WorldTheme.lua line 2 comment only: adapted colors from art — **no file load** (grep: no .png in WorldBuilder.lua) |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/art/04-street-razor.png` | `a22421e35f94b4c71c9fa6cfaef18ff51aaff01f87fe708aaba4ce42ba40321c` | 366,336 | Street / Razor yard | SOURCE_MAP.md only |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/art/05-cemetery.png` | `f0955a4e2153b7ea68ae713c9856434721f850c46e811c0d10f03081536c6d78` | 328,139 | Cemetery | SOURCE_MAP.md only |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/art/06-climax.png` | `52042714da8b97c90ce74f70047f6ba43e9bd8fb61e607937b6aef806fee2cf6` | 315,639 | Stall / tower finale | SOURCE_MAP.md only |

## NOT APPROVED — excluded

Edge-TTS probes (`RU_VOICE_LINES.md`); not production VO; **do not upload**.

- **Count:** 5

| Path | SHA-256 | Bytes | Role | Exclusion reason |
|------|---------|------:|------|------------------|
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/voice-samples/ru_duel.mp3` | `f37ee40adc59a6a073f31224085bd5bd9b0cd821391b67c656e63f2f3bf2d5e3` | 79,149 | Duel VO probe | Edge TTS probe — NOT APPROVED |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/voice-samples/ru_razor.mp3` | `c4f36b0c63317146cf30eed95bdc5df77dee70d7d47a0519424f7b54a8574d91` | 78,285 | Razor VO probe | Edge TTS probe — NOT APPROVED |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/voice-samples/ru_room.mp3` | `85becb27c29defca22da5679905e36990b44123a34e448ec3ffac306a1493416` | 74,061 | House / cold-open VO probe | Edge TTS probe — NOT APPROVED for upload |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/voice-samples/ru_stall_miss.mp3` | `f47f5cff2c4d2c2fc5673912c5d9e3e2ca9c83b9bdfe17d0a782c747c8bd22e6` | 48,333 | Twist / stall_miss probe | Edge TTS probe — NOT APPROVED |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/voice-samples/ru_stall_ok.mp3` | `bf58dfa2e3f4e422820a90af74a48d445052bfdc9e61ccf38dddfaa4a780f689` | 51,117 | Stall success probe | Edge TTS probe — NOT APPROVED |

## MISSING

| Item | Type | Role | Notes | Ref |
|------|------|------|-------|-----|
| `assets/models/meshy/spark.glb` | Mesh | Spark NPC mesh | CC BY 4.0 (Meshy) expected | NpcVisuals.lua npc_spark |
| `data/story/missing-signal/screenplay.json` | Data | Screenplay source | Original PUNK ME | MissingSignalQuest.lua mirror |
| `VoiceManifest angelina_welcome lang=uk|en|da` | Audio | Welcome VO | Original PUNK ME | VoiceManifest.lua |
| `VoiceManifest razor_intro lang=en` | Audio | Razor intro EN | Original PUNK ME | VoiceManifest.lua |
| `VoiceManifest gravedigger_job lang=ru|en` | Audio | Gravedigger job | Original PUNK ME | VoiceManifest.lua |

### Summary

- Upload-ready: **4** files, **14.00 MB**
- License unconfirmed: **1** files, **4.62 MB**
- Reference only: **6** PNGs
- Excluded probes: **5** mp3
