"""Shrinks screenshots over 250 KB by quantising to 256 colours (needs Pillow).

    python tool/screenshots/optimize.py
"""
from pathlib import Path

from PIL import Image

LIMIT = 250 * 1024

for path in sorted(Path(__file__).resolve().parents[2].joinpath("docs/screenshots").glob("*.png")):
    if path.stat().st_size <= LIMIT:
        continue
    image = Image.open(path).convert("RGB")
    image.quantize(colors=256, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).save(path, optimize=True)
    print(f"{path.name}: {path.stat().st_size // 1024} KB")
