#!/usr/bin/env python3
"""Stitch multiple PNG/JPG frames or pages into one labeled, compressed JPEG contact sheet.

Ideal for human and multimodal LLM visual QA without flooding context windows with raw PNGs.

Usage:
    python3 scripts/stitch-sheet.py /tmp/qa.jpg frame1.png frame2.png ...
    python3 scripts/stitch-sheet.py /tmp/qa.jpg --cols 3 --width 1600 --quality 75 frames/*.png
"""
from __future__ import annotations

import argparse
import glob
import math
import os
from PIL import Image, ImageDraw, ImageFont


def collect_inputs(patterns: list[str]) -> list[str]:
    paths: list[str] = []
    for pat in patterns:
        matches = sorted(glob.glob(pat))
        if matches:
            paths.extend(matches)
        elif os.path.isfile(pat):
            paths.append(pat)
    seen: set[str] = set()
    unique: list[str] = []
    for p in paths:
        if p not in seen:
            seen.add(p)
            unique.append(p)
    return unique


def stitch(
    out_path: str,
    inputs: list[str],
    cols: int,
    max_width: int,
    quality: int,
) -> tuple[int, int, int, int]:
    if not inputs:
        raise SystemExit("stitch-sheet: no input images found")

    raw_bytes = sum(os.path.getsize(p) for p in inputs)
    cols = max(1, min(cols, len(inputs)))
    rows = math.ceil(len(inputs) / cols)
    pad = 12
    label_h = 24
    cell_w = max(200, (max_width - pad * (cols + 1)) // cols)

    thumbs: list[tuple[str, Image.Image]] = []
    for p in inputs:
        with Image.open(p) as im:
            im = im.convert("RGB")
            scale = cell_w / im.width
            cell_h = max(1, round(im.height * scale))
            resized = im.resize((cell_w, cell_h), Image.Resampling.LANCZOS)
            thumbs.append((os.path.basename(p), resized))

    row_heights = [
        max(im.height for _, im in thumbs[r * cols : (r + 1) * cols])
        for r in range(rows)
    ]
    sheet_w = pad + cols * (cell_w + pad)
    sheet_h = pad + sum(rh + label_h + pad for rh in row_heights)

    sheet = Image.new("RGB", (sheet_w, sheet_h), (24, 24, 27))
    draw = ImageDraw.Draw(sheet)
    font = ImageFont.load_default()

    y = pad
    for r in range(rows):
        row_items = thumbs[r * cols : (r + 1) * cols]
        rh = row_heights[r]
        for c, (name, im) in enumerate(row_items):
            x = pad + c * (cell_w + pad)
            draw.text((x + 2, y + 4), name[:48], fill=(228, 228, 231), font=font)
            sheet.paste(im, (x, y + label_h))
        y += rh + label_h + pad

    os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
    sheet.save(out_path, format="JPEG", quality=quality, optimize=True, progressive=True)
    out_bytes = os.path.getsize(out_path)
    return sheet_w, sheet_h, raw_bytes, out_bytes


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Stitch images into one compressed JPEG contact sheet."
    )
    parser.add_argument("output", help="Output JPEG path (e.g. /tmp/qa.jpg)")
    parser.add_argument("inputs", nargs="+", help="Image paths or glob patterns")
    parser.add_argument("--cols", type=int, default=3, help="Grid columns (default: 3)")
    parser.add_argument(
        "--width", type=int, default=1600, help="Target sheet width in px (default: 1600)"
    )
    parser.add_argument(
        "--quality", type=int, default=75, help="JPEG quality 1-95 (default: 75)"
    )
    args = parser.parse_args()

    files = collect_inputs(args.inputs)
    w, h, raw_b, out_b = stitch(args.output, files, args.cols, args.width, args.quality)
    ratio = raw_b / out_b if out_b else 0
    print(
        f"Stitched {len(files)} images -> {args.output} ({w}x{h}) | "
        f"{raw_b/1024:.0f} KB -> {out_b/1024:.0f} KB ({ratio:.1f}x smaller)"
    )


if __name__ == "__main__":
    main()
