#!/usr/bin/env python3
"""Turn bake_world.luau .bake_dump.json into Rojo src/Workspace/."""
from __future__ import annotations

import json
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WS = ROOT / "src" / "Workspace"
DUMP = WS / ".bake_dump.json"


def write_model(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main() -> None:
    if not DUMP.is_file():
        raise SystemExit(f"Missing {DUMP} — run lune bake_world.luau first")
    payload = json.loads(DUMP.read_text(encoding="utf-8"))
    nodes = payload.get("nodes") or []
    if len(nodes) < 50:
        raise SystemExit(f"Bake dump too small ({len(nodes)} nodes)")
    if WS.exists():
        shutil.rmtree(WS)
    WS.mkdir(parents=True)
    (WS / "init.meta.json").write_text(
        json.dumps({"className": "Folder", "attributes": {"PunkMePrebaked": True}}, indent=2) + "\n",
        encoding="utf-8",
    )
    folders_written: set[str] = set()

    def ensure_folder(rel: str, class_name: str = "Folder", attrs: dict | None = None) -> None:
        if not rel or rel in folders_written:
            return
        parts = rel.split("/")
        accum = WS
        built = []
        for p in parts:
            built.append(p)
            key = "/".join(built)
            if key in folders_written:
                accum = accum / p
                continue
            d = accum / p
            d.mkdir(parents=True, exist_ok=True)
            meta: dict = {"className": class_name if p == parts[-1] else "Folder"}
            if p == parts[-1] and attrs:
                meta["attributes"] = attrs
            (d / "init.meta.json").write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")
            folders_written.add(key)
            accum = d

    part_count = 0
    for node in nodes:
        cn = node["className"]
        name = node["name"]
        parent = (node.get("parentPath") or "").strip("/")
        if cn == "Folder":
            ensure_folder(f"{parent}/{name}".strip("/") if parent else name, "Folder", node.get("attributes"))
        elif cn in ("Part", "SpawnLocation"):
            ensure_folder(parent)
            rel_dir = WS / parent if parent else WS
            data = {"className": cn, "properties": node.get("properties") or {}}
            if node.get("attributes"):
                data["attributes"] = node["attributes"]
            write_model(rel_dir / f"{name}.model.json", data)
            part_count += 1
        elif cn == "Model":
            rel = f"{parent}/{name}".strip("/") if parent else name
            ensure_folder(rel, "Model", node.get("attributes"))

    cam = payload.get("studioCamera")
    if cam:
        write_model(WS / "StudioCamera.model.json", cam)
    # Rojo attributes on World root may not land in rbxlx — server also keys off part count.
    print(f"[materialize] parts={part_count} folders={len(folders_written)}")
    if part_count < 800:
        raise SystemExit(f"Dense Ch1 bake required ({part_count} parts)")


if __name__ == "__main__":
    main()