#!/usr/bin/env python3
"""Reject frames that are nearly empty (low luma variance vs reference street)."""
from __future__ import annotations

import sys
from pathlib import Path

try:
    from PIL import Image
except ImportError:
    print("SKIP: PIL not installed")
    sys.exit(0)

REF = Path(sys.argv[1]) if len(sys.argv) > 1 else None
FRAME = Path(sys.argv[2]) if len(sys.argv) > 2 else None
if not REF or not FRAME or not REF.is_file() or not FRAME.is_file():
    sys.exit("usage: compare_ch1_frame.py reference.jpg frame.png")


def luma_var(path: Path, crop_frac: float = 0.45) -> float:
    im = Image.open(path).convert("RGB")
    w, h = im.size
    x0, y0 = int(w * (0.5 - crop_frac / 2)), int(h * (0.35 - crop_frac / 2))
    x1, y1 = int(w * (0.5 + crop_frac / 2)), int(h * (0.35 + crop_frac / 2))
    region = im.crop((x0, y0, x1, y1))
    px = region.getdata()
    lumas = [0.299 * r + 0.587 * g + 0.114 * b for r, g, b in px]
    if not lumas:
        return 0.0
    mean = sum(lumas) / len(lumas)
    return sum((v - mean) ** 2 for v in lumas) / len(lumas)


rv = luma_var(REF)
fv = luma_var(FRAME)
print(f"reference_var={rv:.1f} frame_var={fv:.1f}")
if fv < max(120.0, rv * 0.15):
    print("FAIL: frame viewport too flat — likely void/stuck cold open")
    sys.exit(1)
print("PASS")