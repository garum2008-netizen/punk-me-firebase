#!/usr/bin/env python3
"""Fail if port rbxlx would break Studio Play (empty world / no server boot)."""
from __future__ import annotations

import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

PLACE = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("release/PunkMeAngel_Ep1_port.rbxlx")
text = PLACE.read_text(encoding="utf-8", errors="replace")

errors: list[str] = []

# Broken legacy bootstrap at DataModel root (never runs as ServerScriptService)
if re.search(r'<Item class="Script"[^>]*>[\s\S]*?require\(script\.GameServer\)', text):
    errors.append("Found require(script.GameServer) — bootstrap is a root Script, not under ServerScriptService")

if "require(script.Parent.GameServer)" not in text:
    errors.append("Missing require(script.Parent.GameServer) in Bootstrap — server will not start")

# Service ServerScriptService must contain Bootstrap, not be empty
tree = ET.parse(PLACE)
root = tree.getroot()

def children_named(parent, class_name: str | None, name: str):
    for item in parent.findall("Item"):
        props = item.find("Properties")
        if props is None:
            continue
        nm = props.find("string[@name='Name']")
        if nm is None or nm.text != name:
            continue
        if class_name is None or item.get("class") == class_name:
            yield item

def item_name(item) -> str | None:
    props = item.find("Properties")
    if props is None:
        return None
    nm = props.find("string[@name='Name']")
    return nm.text if nm is not None else None

sss_services = [
    it
    for it in root.findall("Item")
    if it.get("class") == "ServerScriptService" and item_name(it) == "ServerScriptService"
]
if not sss_services:
    errors.append("No ServerScriptService service in place file")

bootstrap_under_sss = False
for sss in sss_services:
    for child in sss.findall("Item"):
        if item_name(child) == "Bootstrap":
            bootstrap_under_sss = True
            break
if not bootstrap_under_sss:
    errors.append("No Bootstrap Script child under ServerScriptService — GameServer.start never runs")

# Pre-baked House13 in Workspace.World
has_floor = bool(re.search(r"<string name=\"Name\">House13</string>", text)) and bool(
    re.search(r"<string name=\"Name\">Floor</string>", text)
)
spawn_ok = "SpawnLocation" in text and re.search(
    r"SpawnLocation[\s\S]{0,4000}?<string name=\"Name\">SpawnLocation</string>", text
)
if not has_floor:
    errors.append("Workspace missing baked House13/Floor — Edit mode will show void")

# Local client
if "ClientBootstrap" not in text:
    errors.append("Missing ClientBootstrap LocalScript")

part_count = len(re.findall(r'<Item class="Part"', text))
spawn_count = len(re.findall(r'<Item class="SpawnLocation"', text))
model_count = len(re.findall(r'<Item class="Model"', text))

print(f"verify_port_rbxlx: {PLACE}")
print(f"  Parts={part_count} SpawnLocations={spawn_count} Models={model_count}")

if errors:
    print("FAIL:")
    for e in errors:
        print(f"  - {e}")
    sys.exit(1)

if part_count < 80:
    errors.append(f"Part count too low ({part_count}) — run lune bake_world.luau before build")
    print("FAIL:")
    for e in errors:
        print(f"  - {e}")
    sys.exit(1)

print("PASS")
sys.exit(0)