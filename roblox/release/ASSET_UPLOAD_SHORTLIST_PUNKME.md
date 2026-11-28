# ASSET_UPLOAD_SHORTLIST_PUNKME

Owner **t1782u**: **NO upload GO** (supersedes full `ASSET_UPLOAD_LIST_PUNKME.md`).
Generated 2026-11-28 from Roblox **Ch1 / Missing Signal** code and config refs only.

**Scope:** files referenced by `AvatarPresets.lua`, `VoiceManifest.lua`, `NpcVisuals.lua` / `CharacterDresser.lua` / `RigFactory.lua`, `SOURCE_MAP.md`, `ASSETS_NEEDS_UPLOAD.md`, and Ch1 `RU_VOICE_LINES.md` probes — not the full firebase tree.

**Excluded:** all `qa/` screenshots, worktree duplicate paths (canonical paths under `punk-me-firebase` only), Roblox marketplace animation IDs (`AnimationCatalog.lua`).

- **Upload-ready rows (on disk, deduped by SHA-256):** 16
- **Total size:** 20.94 MB (21,955,029 bytes)
- **Duplicates skipped:** 0

| Canonical path | SHA-256 | Size (bytes) | Roblox type | Ch1 role | License | Attribution (Meshy CC BY 4.0) | Referenced by |
|----------------|---------|-------------:|-------------|----------|---------|------------------------------|---------------|
| `/Users/innakragh/Developer/punk-me-firebase/assets/audio/voice/ru/intro_slide1.ogg` | `591e434f13e33f695b8f45cca4e6e4ddc42d25a24246ea8b833076eed60054ad` | 79,834 | Audio | Angelina welcome (RU) | Original PUNK ME (recorded VO) | — | VoiceManifest.lua angelina_welcome (ru) |
| `/Users/innakragh/Developer/punk-me-firebase/assets/models/meshy/cobalt.glb` | `58d5aa216b1e31efdbe4a94d8c007564b113b684b6a0405e02dea8e1e9e2a667` | 4,466,600 | Mesh | Player preset cobalt | CC BY 4.0 (Meshy) | Cobalt (cobalt.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0. | AvatarPresets.lua (cobalt); ASSETS_NEEDS_UPLOAD.md |
| `/Users/innakragh/Developer/punk-me-firebase/assets/models/meshy/mohawk.glb` | `f66d5de96dac9c9f7226561e897517bcb2dea7fc85c117487b49cb073dc71e80` | 5,134,388 | Mesh | Player preset mohawk | CC BY 4.0 (Meshy) | Mohawk (mohawk.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0. | AvatarPresets.lua (mohawk); ASSETS_NEEDS_UPLOAD.md |
| `/Users/innakragh/Developer/punk-me-firebase/assets/models/meshy/punk_pink.glb` | `6de041fea8d2a30b70f3a86f75f5806efe2edaa76c184cfb81bef88f5a1442d1` | 4,997,884 | Mesh | Angelina / Vienna hero mesh | CC BY 4.0 (Meshy) | Neon Rebel (punk_pink.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0. | AvatarPresets.lua (vienna); ASSETS_NEEDS_UPLOAD.md |
| `/Users/innakragh/Developer/punk-me-firebase/assets/models/meshy/razor.glb` | `6dcda4358f4100c3285b757c89760dc1dab306cae51813a80e8978031f825bf1` | 4,847,292 | Mesh | Razor NPC mesh | CC BY 4.0 (Meshy) | Razor (razor.glb) — third-party Meshy output; shipped in web build. See assets/models/meshy/LICENSE.txt. | AvatarPresets.lua (razor); CharacterDresser/RigFactory import target |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/art/01-title.png` | `801a606baf65fee6ed4da4b64fc32233227db3a9ae7eb08ccd89e9f81852d4fc` | 374,326 | Image (reference) | Ch1 title plate | Original PUNK ME | — | SOURCE_MAP.md |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/art/02-pumpkingrad-skyline.png` | `f44821697a697b3f870cc1b56f68a50385b7c69fa5600e35552c137e7d78df48` | 314,679 | Image (reference) | Pumpkingrad skyline | Original PUNK ME | — | SOURCE_MAP.md; WorldBuilder.lua tone |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/art/03-house13.png` | `c04eccbe31658a09c264523fff91581a3124ca233c42bfafae0cfe113ecc1462` | 398,967 | Image (reference) | House 13 interior | Original PUNK ME | — | SOURCE_MAP.md; WorldBuilder.lua House 13 |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/art/04-street-razor.png` | `a22421e35f94b4c71c9fa6cfaef18ff51aaff01f87fe708aaba4ce42ba40321c` | 366,336 | Image (reference) | Street / Razor yard | Original PUNK ME | — | SOURCE_MAP.md |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/art/05-cemetery.png` | `f0955a4e2153b7ea68ae713c9856434721f850c46e811c0d10f03081536c6d78` | 328,139 | Image (reference) | Cemetery | Original PUNK ME | — | SOURCE_MAP.md |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/art/06-climax.png` | `52042714da8b97c90ce74f70047f6ba43e9bd8fb61e607937b6aef806fee2cf6` | 315,639 | Image (reference) | Stall / tower finale | Original PUNK ME | — | SOURCE_MAP.md |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/voice-samples/ru_duel.mp3` | `f37ee40adc59a6a073f31224085bd5bd9b0cd821391b67c656e63f2f3bf2d5e3` | 79,149 | Audio | Training duel VO probe (RU) | Original PUNK ME (Edge TTS probe) | — | RU_VOICE_LINES.md |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/voice-samples/ru_razor.mp3` | `c4f36b0c63317146cf30eed95bdc5df77dee70d7d47a0519424f7b54a8574d91` | 78,285 | Audio | Razor street VO probe (RU) | Original PUNK ME (Edge TTS probe) | — | VoiceManifest.lua razor_intro (ru); RU_VOICE_LINES.md |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/voice-samples/ru_room.mp3` | `85becb27c29defca22da5679905e36990b44123a34e448ec3ffac306a1493416` | 74,061 | Audio | House / cold-open VO probe (RU) | Original PUNK ME (Edge TTS probe; non-commercial per RU_VOICE_LINES.md) | — | RU_VOICE_LINES.md; Ch1 House 13 VO |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/voice-samples/ru_stall_miss.mp3` | `f47f5cff2c4d2c2fc5673912c5d9e3e2ca9c83b9bdfe17d0a782c747c8bd22e6` | 48,333 | Audio | Fake tower VO probe (RU) | Original PUNK ME (Edge TTS probe) | — | RU_VOICE_LINES.md; Missing Signal twist |
| `/Users/innakragh/Developer/punk-me-firebase/docs/chapter1-story/voice-samples/ru_stall_ok.mp3` | `bf58dfa2e3f4e422820a90af74a48d445052bfdc9e61ccf38dddfaa4a780f689` | 51,117 | Audio | Stall success VO probe (RU) | Original PUNK ME (Edge TTS probe) | — | RU_VOICE_LINES.md |

## MISSING (not upload-ready)

These are required by config or Ch1 but **not on disk** (or no file mapping yet).

| Item | Roblox type | Ch1 role | License / notes | Referenced by |
|------|-------------|----------|-----------------|---------------|
| `assets/models/meshy/spark.glb` | Mesh | Spark NPC mesh | CC BY 4.0 (Meshy) expected | NpcVisuals.lua npc_spark; ASSETS_NEEDS_UPLOAD.md |
| `data/story/missing-signal/screenplay.json` | Data (not a Roblox upload) | Missing Signal screenplay source | Original PUNK ME | MissingSignalQuest.lua mirror; SOURCE_MAP.md (GitHub PR #79) |
| `VoiceManifest slot angelina_welcome lang=uk` | Audio — no uk/ tree on disk | Angelina welcome (UK) | Original PUNK ME | VoiceManifest.lua |
| `VoiceManifest slot angelina_welcome lang=en` | Audio — map when recorded (no intro_slide1.ogg in en/) | Angelina welcome (EN) | Original PUNK ME | VoiceManifest.lua |
| `VoiceManifest slot angelina_welcome lang=da` | Audio — map when recorded | Angelina welcome (DA) | Original PUNK ME | VoiceManifest.lua |
| `VoiceManifest slot razor_intro lang=en` | Audio — no dedicated en file named in repo | Razor intro (EN) | Original PUNK ME | VoiceManifest.lua |
| `VoiceManifest slot gravedigger_job lang=ru` | Audio — not present under assets/audio/ | Gravedigger cemetery job (RU) | Original PUNK ME | VoiceManifest.lua |
| `VoiceManifest slot gravedigger_job lang=en` | Audio — not present under assets/audio/ | Gravedigger cemetery job (EN) | Original PUNK ME | VoiceManifest.lua |

### Totals by type (on disk)

- **Audio:** 6 files, 0.39 MB
- **Image:** 6 files, 2.00 MB
- **Mesh:** 4 files, 18.55 MB

## Code refs with no local binary (in-build only)

- `WorldBuilder.lua`, `WorldTheme.lua`, `CharacterDresser.lua` — procedural geometry; no mesh files.
- `AnimationCatalog.lua` — Roblox default animation asset IDs only.
- `AngelinaLines.lua`, `MissingSignalQuest.lua` — text in source; VO not bound until `VoiceManifest` ids are filled.
