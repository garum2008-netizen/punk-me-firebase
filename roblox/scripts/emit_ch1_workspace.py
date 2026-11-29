#!/usr/bin/env python3
"""Emit Workspace/World geometry as Rojo model JSON (from WorldBuilder coordinates)."""
from __future__ import annotations

import json
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WS = ROOT / "src" / "Workspace"


def w(part: dict) -> str:
    return json.dumps(part, ensure_ascii=False, indent=2)


def part(name: str, size, position, color, material="Concrete", extra=None):
    obj = {
        "className": "Part",
        "properties": {
            "Name": name,
            "Anchored": True,
            "Size": size,
            "Position": position,
            "Color": [c / 255 for c in color],
            "Material": material,
        },
    }
    if extra:
        obj["attributes"] = extra
    return obj


def spawn():
    return {
        "className": "SpawnLocation",
        "properties": {
            "Name": "SpawnLocation",
            "Anchored": True,
            "Enabled": True,
            "Neutral": True,
            "Size": [6, 1, 6],
            "Position": [-5, 3, -5],
            "Color": [1, 0.4, 0.8],
            "Material": "Neon",
        },
    }


def write_model(path: Path, data: dict):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(w(data) + "\n", encoding="utf-8")


def folder(name: str, parent: Path, attrs=None):
    d = parent / name
    meta = {"className": "Folder"}
    if attrs:
        meta["attributes"] = attrs
    d.mkdir(parents=True, exist_ok=True)
    (d / "init.meta.json").write_text(w(meta) + "\n", encoding="utf-8")
    return d


def emit_house13(world: Path):
    h = folder("House13", world)
    write_model(
        h / "Floor.model.json",
        part("Floor", [40, 1, 40], [0, 0, 0], (18, 8, 28)),
    )
    write_model(
        h / "rug.model.json",
        part("rug", [14, 0.2, 10], [-2, 0.6, -6], (160, 30, 120), "Neon"),
    )
    for name, size, pos in [
        ("wall_back", [40, 14, 1], [0, 7, -20]),
        ("wall_left", [1, 14, 40], [-20, 7, 0]),
        ("wall_right", [1, 14, 40], [20, 7, 0]),
    ]:
        write_model(h / f"{name}.model.json", part(name, size, pos, (32, 12, 48)))
    write_model(
        h / "sign_dom13.model.json",
        part("sign_dom13", [6, 2, 0.4], [-5, 7, -20], (18, 8, 28), "Neon"),
    )
    write_model(
        h / "ms_phone.model.json",
        part("ms_phone", [1.2, 0.2, 2], [-12, 5, -17], (30, 30, 35), extra={"MsEvent": "ms_phone_done"}),
    )
    write_model(
        h / "ms_lamp.model.json",
        part("ms_lamp", [2.2, 1.4, 2.2], [6, 5.2, -8], (255, 255, 240), "Neon"),
    )
    write_model(h / "SpawnLocation.model.json", spawn())


def emit_street(world: Path):
    st = folder("Street", world)
    write_model(
        st / "StreetFloor.model.json",
        part("StreetFloor", [60, 1, 30], [80, 0, 0], (28, 26, 34)),
    )
    write_model(
        st / "building_1.model.json",
        part("building_1", [18, 16, 14], [65, 8, 12], (32, 12, 48)),
    )
    write_model(
        st / "building_2.model.json",
        part("building_2", [18, 16, 14], [95, 10, -8], (32, 12, 48)),
    )


def emit_city(world: Path):
    c = folder("City", world)
    write_model(
        c / "CityFloor.model.json",
        part("CityFloor", [40, 1, 40], [80, 0, -60], (50, 50, 55)),
    )
    write_model(
        c / "ms_stall.model.json",
        part("ms_stall", [5, 4, 4], [78, 2, -58], (255, 40, 140), "Neon"),
    )
    write_model(
        c / "ms_tower_screen.model.json",
        part("ms_tower_screen", [3, 3, 1], [88, 6, -65], (255, 180, 120), extra={"MsEvent": "ms_twist_seen"}),
    )


def emit_cemetery(world: Path):
    cm = folder("Cemetery", world)
    write_model(
        cm / "CemeteryGround.model.json",
        part("CemeteryGround", [50, 1, 50], [0, 0, 120], (35, 50, 40)),
    )


def main():
    if WS.exists():
        shutil.rmtree(WS)
    WS.mkdir(parents=True)
    (WS / "init.meta.json").write_text(
        w({"className": "Folder", "attributes": {"PunkMePrebaked": True}}) + "\n",
        encoding="utf-8",
    )
    emit_house13(WS)
    emit_street(WS)
    emit_city(WS)
    emit_cemetery(WS)
    cam = {
        "className": "Camera",
        "properties": {
            "Name": "StudioCamera",
            "CFrame": [-8, 12, 10, 0.866, -0.223, 0.447, 0, 0.894, 0.447, -0.5, -0.387, 0.774],
        },
    }
    write_model(WS / "StudioCamera.model.json", cam)
    print(f"[emit_ch1_workspace] wrote {WS}")


if __name__ == "__main__":
    main()