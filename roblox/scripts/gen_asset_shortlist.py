#!/usr/bin/env python3
"""Generate ASSET_UPLOAD_SHORTLIST_PUNKME.md + ATTRIBUTION.md (inventory only)."""
from __future__ import annotations

import hashlib
from datetime import date
from pathlib import Path

FIREBASE = Path("/Users/innakragh/Developer/punk-me-firebase")
OUT_DIR = Path(__file__).resolve().parent.parent / "release"

ENTRIES = [
    (
        "assets/models/meshy/punk_pink.glb",
        "AvatarPresets.lua (vienna); ASSETS_NEEDS_UPLOAD.md",
        "Angelina / Vienna hero mesh",
        "CC BY 4.0 (Meshy)",
        "Neon Rebel (punk_pink.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0.",
        "Mesh",
    ),
    (
        "assets/models/meshy/cobalt.glb",
        "AvatarPresets.lua (cobalt); ASSETS_NEEDS_UPLOAD.md",
        "Player preset cobalt",
        "CC BY 4.0 (Meshy)",
        "Cobalt (cobalt.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0.",
        "Mesh",
    ),
    (
        "assets/models/meshy/mohawk.glb",
        "AvatarPresets.lua (mohawk); ASSETS_NEEDS_UPLOAD.md",
        "Player preset mohawk",
        "CC BY 4.0 (Meshy)",
        "Mohawk (mohawk.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0.",
        "Mesh",
    ),
    (
        "assets/models/meshy/razor.glb",
        "AvatarPresets.lua (razor); CharacterDresser/RigFactory import target",
        "Razor NPC mesh",
        "CC BY 4.0 (Meshy)",
        "Razor (razor.glb) — third-party Meshy output; shipped in web build. See assets/models/meshy/LICENSE.txt.",
        "Mesh",
    ),
    (
        "docs/chapter1-story/art/01-title.png",
        "SOURCE_MAP.md",
        "Ch1 title plate",
        "Original PUNK ME",
        "",
        "Image (reference)",
    ),
    (
        "docs/chapter1-story/art/02-pumpkingrad-skyline.png",
        "SOURCE_MAP.md; WorldBuilder.lua tone",
        "Pumpkingrad skyline",
        "Original PUNK ME",
        "",
        "Image (reference)",
    ),
    (
        "docs/chapter1-story/art/03-house13.png",
        "SOURCE_MAP.md; WorldBuilder.lua House 13",
        "House 13 interior",
        "Original PUNK ME",
        "",
        "Image (reference)",
    ),
    (
        "docs/chapter1-story/art/04-street-razor.png",
        "SOURCE_MAP.md",
        "Street / Razor yard",
        "Original PUNK ME",
        "",
        "Image (reference)",
    ),
    (
        "docs/chapter1-story/art/05-cemetery.png",
        "SOURCE_MAP.md",
        "Cemetery",
        "Original PUNK ME",
        "",
        "Image (reference)",
    ),
    (
        "docs/chapter1-story/art/06-climax.png",
        "SOURCE_MAP.md",
        "Stall / tower finale",
        "Original PUNK ME",
        "",
        "Image (reference)",
    ),
    (
        "docs/chapter1-story/voice-samples/ru_room.mp3",
        "RU_VOICE_LINES.md; Ch1 House 13 VO",
        "House / cold-open VO probe (RU)",
        "Original PUNK ME (Edge TTS probe; non-commercial per RU_VOICE_LINES.md)",
        "",
        "Audio",
    ),
    (
        "docs/chapter1-story/voice-samples/ru_razor.mp3",
        "VoiceManifest.lua razor_intro (ru); RU_VOICE_LINES.md",
        "Razor street VO probe (RU)",
        "Original PUNK ME (Edge TTS probe)",
        "",
        "Audio",
    ),
    (
        "docs/chapter1-story/voice-samples/ru_duel.mp3",
        "RU_VOICE_LINES.md",
        "Training duel VO probe (RU)",
        "Original PUNK ME (Edge TTS probe)",
        "",
        "Audio",
    ),
    (
        "docs/chapter1-story/voice-samples/ru_stall_ok.mp3",
        "RU_VOICE_LINES.md",
        "Stall success VO probe (RU)",
        "Original PUNK ME (Edge TTS probe)",
        "",
        "Audio",
    ),
    (
        "docs/chapter1-story/voice-samples/ru_stall_miss.mp3",
        "RU_VOICE_LINES.md; Missing Signal twist",
        "Fake tower VO probe (RU)",
        "Original PUNK ME (Edge TTS probe)",
        "",
        "Audio",
    ),
    (
        "assets/audio/voice/ru/intro_slide1.ogg",
        "VoiceManifest.lua angelina_welcome (ru)",
        "Angelina welcome (RU)",
        "Original PUNK ME (recorded VO)",
        "",
        "Audio",
    ),
]

MISSING = [
    (
        "assets/models/meshy/spark.glb",
        "NpcVisuals.lua npc_spark; ASSETS_NEEDS_UPLOAD.md",
        "Spark NPC mesh",
        "CC BY 4.0 (Meshy) expected",
        "Spark (spark.glb) — attribute when generated: Meshy (https://meshy.ai), CC BY 4.0.",
        "Mesh",
    ),
    (
        "data/story/missing-signal/screenplay.json",
        "MissingSignalQuest.lua mirror; SOURCE_MAP.md (GitHub PR #79)",
        "Missing Signal screenplay source",
        "Original PUNK ME",
        "",
        "Data (not a Roblox upload)",
    ),
    (
        "VoiceManifest slot angelina_welcome lang=uk",
        "VoiceManifest.lua",
        "Angelina welcome (UK)",
        "Original PUNK ME",
        "",
        "Audio — no uk/ tree on disk",
    ),
    (
        "VoiceManifest slot angelina_welcome lang=en",
        "VoiceManifest.lua",
        "Angelina welcome (EN)",
        "Original PUNK ME",
        "",
        "Audio — map when recorded (no intro_slide1.ogg in en/)",
    ),
    (
        "VoiceManifest slot angelina_welcome lang=da",
        "VoiceManifest.lua",
        "Angelina welcome (DA)",
        "Original PUNK ME",
        "",
        "Audio — map when recorded",
    ),
    (
        "VoiceManifest slot razor_intro lang=en",
        "VoiceManifest.lua",
        "Razor intro (EN)",
        "Original PUNK ME",
        "",
        "Audio — no dedicated en file named in repo",
    ),
    (
        "VoiceManifest slot gravedigger_job lang=ru",
        "VoiceManifest.lua",
        "Gravedigger cemetery job (RU)",
        "Original PUNK ME",
        "",
        "Audio — not present under assets/audio/",
    ),
    (
        "VoiceManifest slot gravedigger_job lang=en",
        "VoiceManifest.lua",
        "Gravedigger cemetery job (EN)",
        "Original PUNK ME",
        "",
        "Audio — not present under assets/audio/",
    ),
]


def sha256_file(path: Path) -> tuple[int, str]:
    data = path.read_bytes()
    return len(data), hashlib.sha256(data).hexdigest()


def main() -> None:
    seen: dict[str, dict] = {}
    dup_skipped: list[str] = []
    for rel, code_ref, role, lic, attrib, rtype in ENTRIES:
        path = FIREBASE / rel
        if not path.is_file():
            raise SystemExit(f"expected on disk: {path}")
        size, digest = sha256_file(path)
        if digest in seen:
            dup_skipped.append(f"{rel} (same as {seen[digest]['rel']})")
            continue
        seen[digest] = {
            "path": str(path),
            "rel": rel,
            "size": size,
            "sha256": digest,
            "code_ref": code_ref,
            "role": role,
            "license": lic,
            "attribution": attrib,
            "roblox_type": rtype,
        }

    rows = sorted(seen.values(), key=lambda r: r["path"])
    total_bytes = sum(r["size"] for r in rows)
    total_mb = total_bytes / (1024 * 1024)

    shortlist = OUT_DIR / "ASSET_UPLOAD_SHORTLIST_PUNKME.md"
    attrib_path = OUT_DIR / "ATTRIBUTION.md"

    lines = [
        "# ASSET_UPLOAD_SHORTLIST_PUNKME",
        "",
        "Owner **t1782u**: **NO upload GO** (supersedes full `ASSET_UPLOAD_LIST_PUNKME.md`).",
        f"Generated {date.today().isoformat()} from Roblox **Ch1 / Missing Signal** code and config refs only.",
        "",
        "**Scope:** files referenced by `AvatarPresets.lua`, `VoiceManifest.lua`, `NpcVisuals.lua` / `CharacterDresser.lua` / `RigFactory.lua`, `SOURCE_MAP.md`, `ASSETS_NEEDS_UPLOAD.md`, and Ch1 `RU_VOICE_LINES.md` probes — not the full firebase tree.",
        "",
        "**Excluded:** all `qa/` screenshots, worktree duplicate paths (canonical paths under `punk-me-firebase` only), Roblox marketplace animation IDs (`AnimationCatalog.lua`).",
        "",
        f"- **Upload-ready rows (on disk, deduped by SHA-256):** {len(rows)}",
        f"- **Total size:** {total_mb:.2f} MB ({total_bytes:,} bytes)",
        f"- **Duplicates skipped:** {len(dup_skipped)}",
        "",
        "| Canonical path | SHA-256 | Size (bytes) | Roblox type | Ch1 role | License | Attribution (Meshy CC BY 4.0) | Referenced by |",
        "|----------------|---------|-------------:|-------------|----------|---------|------------------------------|---------------|",
    ]
    for r in rows:
        attr = r["attribution"].replace("|", "\\|") if r["attribution"] else "—"
        lines.append(
            f"| `{r['path']}` | `{r['sha256']}` | {r['size']:,} | {r['roblox_type']} | {r['role']} | {r['license']} | {attr} | {r['code_ref']} |"
        )

    if dup_skipped:
        lines += ["", "### Deduped away (same SHA-256 as a row above)", ""]
        for d in dup_skipped:
            lines.append(f"- {d}")

    lines += [
        "",
        "## MISSING (not upload-ready)",
        "",
        "These are required by config or Ch1 but **not on disk** (or no file mapping yet).",
        "",
        "| Item | Roblox type | Ch1 role | License / notes | Referenced by |",
        "|------|-------------|----------|-----------------|---------------|",
    ]
    for item in MISSING:
        if len(item) == 6:
            rel, code_ref, role, lic, attrib, rtype = item
            lines.append(f"| `{rel}` | {rtype} | {role} | {lic} | {code_ref} |")
        else:
            key, code_ref, role, lic, note, rtype = item
            lines.append(f"| {key} | {rtype} | {role} | {lic} — {note} | {code_ref} |")

    lines += [
        "",
        "### Totals by type (on disk)",
        "",
    ]
    by_type: dict[str, tuple[int, int]] = {}
    for r in rows:
        t = r["roblox_type"].split()[0]
        n, b = by_type.get(t, (0, 0))
        by_type[t] = (n + 1, b + r["size"])
    for t in sorted(by_type):
        n, b = by_type[t]
        lines.append(f"- **{t}:** {n} files, {b / (1024 * 1024):.2f} MB")

    lines += [
        "",
        "## Code refs with no local binary (in-build only)",
        "",
        "- `WorldBuilder.lua`, `WorldTheme.lua`, `CharacterDresser.lua` — procedural geometry; no mesh files.",
        "- `AnimationCatalog.lua` — Roblox default animation asset IDs only.",
        "- `AngelinaLines.lua`, `MissingSignalQuest.lua` — text in source; VO not bound until `VoiceManifest` ids are filled.",
        "",
    ]
    shortlist.write_text("\n".join(lines), encoding="utf-8")

    meshy_rows = [r for r in rows if "Meshy" in r["license"]]
    attrib_lines = [
        "# ATTRIBUTION.md — Punk Me Angel Roblox (Ch1 shortlist)",
        "",
        "Meshy **CC BY 4.0** models listed in `ASSET_UPLOAD_SHORTLIST_PUNKME.md`.",
        "Full license text: https://creativecommons.org/licenses/by/4.0/",
        "",
        "Source file on disk: `punk-me-firebase/assets/models/meshy/LICENSE.txt`",
        "",
        "Attribution: 3D-модели созданы с помощью Meshy (meshy.ai), CC BY 4.0.",
        "",
        "## Per-model attribution (exact text)",
        "",
    ]
    for r in meshy_rows:
        attrib_lines += [
            f"### `{Path(r['rel']).name}`",
            "",
            r["attribution"] or "Generated with Meshy (https://meshy.ai), licensed CC BY 4.0.",
            "",
            f"- SHA-256: `{r['sha256']}`",
            f"- Path: `{r['path']}`",
            "",
        ]
    attrib_lines += [
        "## Spark (missing on disk)",
        "",
        "When `spark.glb` is added, use the same Meshy CC BY 4.0 attribution line as other Meshy exports.",
        "",
    ]
    attrib_path.write_text("\n".join(attrib_lines), encoding="utf-8")
    print(f"Wrote {shortlist} and {attrib_path} ({len(rows)} rows, {total_mb:.2f} MB)")


if __name__ == "__main__":
    main()