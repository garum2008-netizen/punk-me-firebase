#!/usr/bin/env python3
"""Flatten src/Workspace into release/plugin_bake_bundle.json for PunkMeCh1DiskSync plugin."""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WS = ROOT / "src" / "Workspace"
OUT = ROOT / "release" / "plugin_bake_bundle.json"
SCRIPT_ROOTS = (
    ("ServerScriptService", ROOT / "src" / "ServerScriptService"),
    ("StarterPlayer.StarterPlayerScripts", ROOT / "src" / "StarterPlayer" / "StarterPlayerScripts"),
    ("ReplicatedStorage.Shared", ROOT / "src" / "ReplicatedStorage" / "Shared"),
)


def walk_workspace() -> list[dict]:
    nodes: list[dict] = []

    def walk(dir_path: Path, parent_path: str) -> None:
        meta = dir_path / "init.meta.json"
        if meta.is_file() and parent_path:
            data = json.loads(meta.read_text(encoding="utf-8"))
            nodes.append(
                {
                    "kind": "folder",
                    "name": dir_path.name,
                    "parentPath": parent_path,
                    "className": data.get("className", "Folder"),
                    "attributes": data.get("attributes"),
                }
            )
        this_path = f"{parent_path}/{dir_path.name}".strip("/") if parent_path else dir_path.name
        if not meta.is_file() and parent_path:
            nodes.append(
                {"kind": "folder", "name": dir_path.name, "parentPath": parent_path, "className": "Folder"}
            )
        for child in sorted(dir_path.iterdir()):
            if child.name == "init.meta.json":
                continue
            if child.is_dir():
                walk(child, this_path)
            elif child.suffix == ".json" and child.name.endswith(".model.json"):
                data = json.loads(child.read_text(encoding="utf-8"))
                nodes.append(
                    {
                        "kind": "instance",
                        "name": child.name[: -len(".model.json")],
                        "parentPath": this_path,
                        "className": data["className"],
                        "properties": data.get("properties") or {},
                        "attributes": data.get("attributes"),
                    }
                )

    if not WS.is_dir():
        raise SystemExit(f"Missing {WS}")
    (WS / "init.meta.json").read_text(encoding="utf-8")  # root meta exists
    for child in sorted(WS.iterdir()):
        if child.is_dir():
            walk(child, "World")
        elif child.name.endswith(".model.json"):
            data = json.loads(child.read_text(encoding="utf-8"))
            nodes.append(
                {
                    "kind": "instance",
                    "name": child.name[: -len(".model.json")],
                    "parentPath": "World",
                    "className": data["className"],
                    "properties": data.get("properties") or {},
                    "attributes": data.get("attributes"),
                }
            )

    return nodes


def collect_scripts() -> list[dict]:
    out: list[dict] = []
    for roblox_prefix, base in SCRIPT_ROOTS:
        if not base.is_dir():
            continue
        for path in sorted(base.rglob("*.lua")):
            rel = path.relative_to(base).as_posix()
            inst_name = path.name
            for suffix in (".server.lua", ".client.lua", ".lua"):
                if inst_name.endswith(suffix):
                    inst_name = inst_name[: -len(suffix)]
                    break
            parent = roblox_prefix if rel.count("/") == 0 else f"{roblox_prefix}.{Path(rel).parent.as_posix().replace('/', '.')}"
            if path.name.endswith(".server.lua"):
                class_name = "Script"
            elif path.name.endswith(".client.lua"):
                class_name = "LocalScript"
            else:
                class_name = "ModuleScript"
            out.append(
                {
                    "diskPath": str(path),
                    "parentPath": parent,
                    "name": inst_name,
                    "className": class_name,
                }
            )
    return out


def main() -> None:
    nodes = walk_workspace()
    inst = sum(1 for n in nodes if n["kind"] == "instance")
    payload = {
        "version": 1,
        "rootFolder": "World",
        "instanceCount": inst,
        "nodes": nodes,
        "scripts": collect_scripts(),
        "workspaceAttributes": {
            "PunkMeAcceptanceRun": True,
            "PunkMeStreetStillSec": 40,
            "PunkMeFastAcceptance": True,
            "PunkMeResetStory": True,
            "PunkMeAutoPlaytest": False,
        },
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(payload, ensure_ascii=False), encoding="utf-8")
    print(f"[plugin_bundle] instances={inst} nodes={len(nodes)} -> {OUT}")


if __name__ == "__main__":
    main()