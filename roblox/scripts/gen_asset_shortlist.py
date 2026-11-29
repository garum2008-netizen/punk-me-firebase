#!/usr/bin/env python3
"""Generate ASSET_UPLOAD_SHORTLIST_PUNKME.md + ATTRIBUTION.md (inventory only)."""
from __future__ import annotations

import hashlib
from datetime import date
from pathlib import Path

FIREBASE = Path("/Users/innakragh/Developer/punk-me-firebase")
OUT_DIR = Path(__file__).resolve().parent.parent / "release"
LICENSE_TXT = """Neon Rebel (punk_pink.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0.
Mohawk (mohawk.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0.
Cobalt (cobalt.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0.

Attribution: 3D-модели созданы с помощью Meshy (meshy.ai), CC BY 4.0."""

UPLOAD_READY = [
    (
        "assets/models/meshy/punk_pink.glb",
        "AvatarPresets.lua (vienna); ASSETS_NEEDS_UPLOAD.md",
        "Angelina / Vienna hero mesh",
        "CC BY 4.0 (Meshy) — named in LICENSE.txt",
        "Neon Rebel (punk_pink.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0.",
        "Mesh",
    ),
    (
        "assets/models/meshy/cobalt.glb",
        "AvatarPresets.lua (cobalt); ASSETS_NEEDS_UPLOAD.md",
        "Player preset cobalt",
        "CC BY 4.0 (Meshy) — named in LICENSE.txt",
        "Cobalt (cobalt.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0.",
        "Mesh",
    ),
    (
        "assets/models/meshy/mohawk.glb",
        "AvatarPresets.lua (mohawk); ASSETS_NEEDS_UPLOAD.md",
        "Player preset mohawk",
        "CC BY 4.0 (Meshy) — named in LICENSE.txt",
        "Mohawk (mohawk.glb) — generated with Meshy (https://meshy.ai), licensed CC BY 4.0.",
        "Mesh",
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

LICENSE_UNCONFIRMED = [
    (
        "assets/models/meshy/razor.glb",
        "AvatarPresets.lua (razor); ASSETS_NEEDS_UPLOAD.md",
        "Razor NPC mesh",
        "Meshy CC BY 4.0 claimed in ASSETS_NEEDS_UPLOAD; **not named in LICENSE.txt**",
        "Use Meshy CC BY 4.0 attribution pattern when owner confirms same toolchain.",
        "Mesh",
    ),
]

REFERENCE_ONLY = [
    (
        "docs/chapter1-story/art/01-title.png",
        "SOURCE_MAP.md only — no ContentProvider / ImageLabel in roblox src",
        "Ch1 title plate",
        "Original PUNK ME",
    ),
    (
        "docs/chapter1-story/art/02-pumpkingrad-skyline.png",
        "SOURCE_MAP.md only",
        "Pumpkingrad skyline",
        "Original PUNK ME",
    ),
    (
        "docs/chapter1-story/art/03-house13.png",
        "WorldTheme.lua line 2 comment only: adapted colors from art — **no file load** (grep: no .png in WorldBuilder.lua)",
        "House 13 interior art plate",
        "Original PUNK ME",
    ),
    (
        "docs/chapter1-story/art/04-street-razor.png",
        "SOURCE_MAP.md only",
        "Street / Razor yard",
        "Original PUNK ME",
    ),
    (
        "docs/chapter1-story/art/05-cemetery.png",
        "SOURCE_MAP.md only",
        "Cemetery",
        "Original PUNK ME",
    ),
    (
        "docs/chapter1-story/art/06-climax.png",
        "SOURCE_MAP.md only",
        "Stall / tower finale",
        "Original PUNK ME",
    ),
]

NOT_APPROVED = [
    (
        "docs/chapter1-story/voice-samples/ru_room.mp3",
        "RU_VOICE_LINES.md — Edge TTS probe; non-commercial per doc",
        "House / cold-open VO probe",
        "Edge TTS probe — NOT APPROVED for upload",
    ),
    (
        "docs/chapter1-story/voice-samples/ru_razor.mp3",
        "RU_VOICE_LINES.md",
        "Razor VO probe",
        "Edge TTS probe — NOT APPROVED",
    ),
    (
        "docs/chapter1-story/voice-samples/ru_duel.mp3",
        "RU_VOICE_LINES.md",
        "Duel VO probe",
        "Edge TTS probe — NOT APPROVED",
    ),
    (
        "docs/chapter1-story/voice-samples/ru_stall_ok.mp3",
        "RU_VOICE_LINES.md",
        "Stall success probe",
        "Edge TTS probe — NOT APPROVED",
    ),
    (
        "docs/chapter1-story/voice-samples/ru_stall_miss.mp3",
        "RU_VOICE_LINES.md",
        "Twist / stall_miss probe",
        "Edge TTS probe — NOT APPROVED",
    ),
]

MISSING = [
    (
        "assets/models/meshy/spark.glb",
        "NpcVisuals.lua npc_spark",
        "Spark NPC mesh",
        "CC BY 4.0 (Meshy) expected",
        "Mesh",
    ),
    (
        "data/story/missing-signal/screenplay.json",
        "MissingSignalQuest.lua mirror",
        "Screenplay source",
        "Original PUNK ME",
        "Data",
    ),
    (
        "VoiceManifest angelina_welcome lang=uk|en|da",
        "VoiceManifest.lua",
        "Welcome VO",
        "Original PUNK ME",
        "Audio",
    ),
    (
        "VoiceManifest razor_intro lang=en",
        "VoiceManifest.lua",
        "Razor intro EN",
        "Original PUNK ME",
        "Audio",
    ),
    (
        "VoiceManifest gravedigger_job lang=ru|en",
        "VoiceManifest.lua",
        "Gravedigger job",
        "Original PUNK ME",
        "Audio",
    ),
]


def sha256_file(path: Path) -> tuple[int, str]:
    data = path.read_bytes()
    return len(data), hashlib.sha256(data).hexdigest()


def collect_rows(items: list) -> list[dict]:
    seen: dict[str, dict] = {}
    for row in items:
        rel = row[0]
        path = FIREBASE / rel
        if not path.is_file():
            raise SystemExit(f"expected on disk: {path}")
        size, digest = sha256_file(path)
        if digest in seen:
            continue
        entry: dict = {
            "path": str(path),
            "rel": rel,
            "size": size,
            "sha256": digest,
            "code_ref": row[1],
            "role": row[2],
            "license": row[3],
        }
        if len(row) >= 6:
            entry["attribution"] = row[4]
            entry["roblox_type"] = row[5]
        seen[digest] = entry
    return sorted(seen.values(), key=lambda r: r["path"])


def main() -> None:
    upload_rows = collect_rows(UPLOAD_READY)
    unconf_rows = collect_rows(LICENSE_UNCONFIRMED)
    ref_rows = collect_rows(REFERENCE_ONLY)
    excluded_rows = collect_rows(NOT_APPROVED)

    upload_bytes = sum(r["size"] for r in upload_rows)
    unconf_bytes = sum(r["size"] for r in unconf_rows)

    shortlist = OUT_DIR / "ASSET_UPLOAD_SHORTLIST_PUNKME.md"
    attrib_path = OUT_DIR / "ATTRIBUTION.md"

    lines = [
        "# ASSET_UPLOAD_SHORTLIST_PUNKME",
        "",
        "Owner **t1782u**: **NO upload GO**.",
        f"Regenerated {date.today().isoformat()} after CEO shortlist review.",
        "",
        "## Upload-ready (on disk)",
        "",
        f"- **Count:** {len(upload_rows)}",
        f"- **Total:** {upload_bytes / (1024 * 1024):.2f} MB ({upload_bytes:,} bytes)",
        "",
        "| Path | SHA-256 | Bytes | Type | Role | License | Attribution | Ref |",
        "|------|---------|------:|------|------|---------|-------------|-----|",
    ]
    for r in upload_rows:
        attr = r.get("attribution", "") or "—"
        lines.append(
            f"| `{r['path']}` | `{r['sha256']}` | {r['size']:,} | {r['roblox_type']} | {r['role']} | {r['license']} | {attr} | {r['code_ref']} |"
        )

    lines += [
        "",
        "## License unconfirmed",
        "",
        "`assets/models/meshy/LICENSE.txt` quotes:",
        "",
        "```",
        LICENSE_TXT,
        "```",
        "",
        "**`razor.glb` is not listed in LICENSE.txt** (only punk_pink, mohawk, cobalt). Listed here until owner confirms Meshy provenance.",
        "",
        f"- **Count:** {len(unconf_rows)}",
        f"- **Total:** {unconf_bytes / (1024 * 1024):.2f} MB",
        "",
        "| Path | SHA-256 | Bytes | Role | Notes | Ref |",
        "|------|---------|------:|------|-------|-----|",
    ]
    for r in unconf_rows:
        lines.append(
            f"| `{r['path']}` | `{r['sha256']}` | {r['size']:,} | {r['role']} | {r['license']} | {r['code_ref']} |"
        )

    lines += [
        "",
        "## Reference only (not upload-ready)",
        "",
        "None of these PNGs are loaded by rbx asset id or `ContentProvider` in the current Roblox src; `WorldBuilder.lua` builds procedural Parts only.",
        "",
        f"- **Count:** {len(ref_rows)}",
        "",
        "| Path | SHA-256 | Bytes | Role | Why reference-only |",
        "|------|---------|------:|------|-------------------|",
    ]
    for r in ref_rows:
        lines.append(
            f"| `{r['path']}` | `{r['sha256']}` | {r['size']:,} | {r['role']} | {r['code_ref']} |"
        )

    lines += [
        "",
        "## NOT APPROVED — excluded",
        "",
        "Edge-TTS probes (`RU_VOICE_LINES.md`); not production VO; **do not upload**.",
        "",
        f"- **Count:** {len(excluded_rows)}",
        "",
        "| Path | SHA-256 | Bytes | Role | Exclusion reason |",
        "|------|---------|------:|------|------------------|",
    ]
    for r in excluded_rows:
        lines.append(
            f"| `{r['path']}` | `{r['sha256']}` | {r['size']:,} | {r['role']} | {r['license']} |"
        )

    lines += [
        "",
        "## MISSING",
        "",
        "| Item | Type | Role | Notes | Ref |",
        "|------|------|------|-------|-----|",
    ]
    for rel, cref, role, lic, rtype in MISSING:
        lines.append(f"| `{rel}` | {rtype} | {role} | {lic} | {cref} |")

    lines += [
        "",
        "### Summary",
        "",
        f"- Upload-ready: **{len(upload_rows)}** files, **{upload_bytes / (1024 * 1024):.2f} MB**",
        f"- License unconfirmed: **{len(unconf_rows)}** files, **{unconf_bytes / (1024 * 1024):.2f} MB**",
        f"- Reference only: **{len(ref_rows)}** PNGs",
        f"- Excluded probes: **{len(excluded_rows)}** mp3",
        "",
    ]
    shortlist.write_text("\n".join(lines), encoding="utf-8")

    meshy_ok = [r for r in upload_rows if "Mesh" == r["roblox_type"]]
    attrib_lines = [
        "# ATTRIBUTION.md — Punk Me Angel Roblox (Ch1 shortlist)",
        "",
        "## LICENSE.txt (verbatim)",
        "",
        "```",
        LICENSE_TXT,
        "```",
        "",
        "## Models covered by LICENSE.txt (upload-ready)",
        "",
    ]
    for r in meshy_ok:
        attrib_lines += [
            f"### `{Path(r['rel']).name}`",
            "",
            r.get("attribution", ""),
            "",
            f"SHA-256: `{r['sha256']}`",
            "",
        ]
    attrib_lines += [
        "## razor.glb — not named in LICENSE.txt",
        "",
        "Held in **license unconfirmed** until owner attests Meshy CC BY 4.0 for this file.",
        "",
    ]
    attrib_path.write_text("\n".join(attrib_lines), encoding="utf-8")
    print("wrote", shortlist, len(upload_rows), "upload-ready")


if __name__ == "__main__":
    main()