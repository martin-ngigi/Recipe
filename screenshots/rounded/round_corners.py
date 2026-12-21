#!/usr/bin/env python3
"""Give README screenshots iPhone-style rounded corners.

Reads every PNG/JPG in screenshots/ and writes a PNG with transparent,
anti-aliased rounded corners to screenshots/rounded/.

Usage (from the repo root):
    pip3 install pillow
    python3 scripts/round_corners.py
"""

from pathlib import Path

from PIL import Image, ImageDraw

SRC = Path("screenshots")
DST = SRC / "rounded"
RADIUS_RATIO = 0.14  # corner radius as a fraction of image width (~iPhone display radius)
SUPERSAMPLE = 4      # draw the mask larger, then shrink it for smooth edges


def round_image(path: Path) -> None:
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
    img.save(DST / f"{path.stem}.png")
    print(f"rounded {path.name}")


def main() -> None:
    DST.mkdir(parents=True, exist_ok=True)
    files = sorted(p for p in SRC.iterdir() if p.suffix.lower() in {".png", ".jpg", ".jpeg"})
    for path in files:
        round_image(path)
    print(f"Done: {len(files)} images -> {DST}/")


if __name__ == "__main__":
    main()
