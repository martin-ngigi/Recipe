#!/usr/bin/env python3
"""Give README screenshots iPhone-style rounded corners.

Scans a source folder (recursively, including Xcode .imageset folders) for
PNG/JPG files and writes PNGs with transparent, anti-aliased rounded corners
to the destination folder. Originals are never modified.

Usage (any working directory):
    pip3 install pillow
    python3 scripts/round_corners.py <source_dir> [dest_dir]

Examples:
    python3 scripts/round_corners.py screenshots/originals
    python3 scripts/round_corners.py Recipe/Assets.xcassets/screenshots

dest_dir defaults to <repo>/screenshots/rounded, which is what README.md uses.
"""

import sys
from pathlib import Path

from PIL import Image, ImageDraw

REPO_ROOT = Path(__file__).resolve().parent.parent
DEFAULT_DST = REPO_ROOT / "screenshots" / "rounded"
EXTENSIONS = {".png", ".jpg", ".jpeg"}
RADIUS_RATIO = 0.14  # corner radius as a fraction of image width (~iPhone display radius)
SUPERSAMPLE = 4      # draw the mask larger, then shrink it for smooth edges


def output_name(path: Path) -> str:
    """Xcode stores images as <Name>.imageset/<file>.png: use the imageset name."""
    if path.parent.suffix == ".imageset":
        return path.parent.stem
    return path.stem


def round_image(path: Path, dst: Path) -> Path:
    img = Image.open(path).convert("RGBA")
    width, height = img.size
    radius = int(width * RADIUS_RATIO)

    mask = Image.new("L", (width * SUPERSAMPLE, height * SUPERSAMPLE), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, width * SUPERSAMPLE - 1, height * SUPERSAMPLE - 1),
        radius=radius * SUPERSAMPLE,
        fill=255,
    )
    img.putalpha(mask.resize((width, height), Image.LANCZOS))

    out = dst / f"{output_name(path)}.png"
    img.save(out)
    return out


def main() -> int:
    if len(sys.argv) < 2:
        print(__doc__)
        return 1

    src = Path(sys.argv[1]).expanduser().resolve()
    dst = Path(sys.argv[2]).expanduser().resolve() if len(sys.argv) > 2 else DEFAULT_DST

    if not src.is_dir():
        print(f"Source folder not found: {src}")
        return 1

    files = sorted(
        p for p in src.rglob("*")
        if p.suffix.lower() in EXTENSIONS and dst not in p.parents
    )
    if not files:
        print(f"No PNG/JPG files found under {src}")
        return 1

    dst.mkdir(parents=True, exist_ok=True)
    for path in files:
        out = round_image(path, dst)
        corner_alpha = Image.open(out).getpixel((0, 0))[3]
        status = "ok" if corner_alpha == 0 else "CHECK: corner not transparent"
        print(f"{out.name}: {status}")

    print(f"Done: {len(files)} images -> {dst}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
